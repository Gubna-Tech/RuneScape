; Shared NaturalClick settings. The Launcher is the only profile writer.
LLARS_MotionFields()
{
    return [{key:"bend", title:"Short bend", low:0, high:180, manualLow:0, manualHigh:300, hint:"Extra arc below 350 px. Try a 150 px reach."}
        , {key:"fine", title:"Fine wind", low:0, high:160, manualLow:0, manualHigh:250, hint:"Small, quick sideways changes."}
        , {key:"drift", title:"Drift", low:0, high:160, manualLow:0, manualHigh:250, hint:"Slower changes of direction over a long reach."}
        , {key:"corridor", title:"Corridor", low:50, high:150, manualLow:0, manualHigh:250, hint:"Room to wander before the path is drawn back."}
        , {key:"speed", title:"Speed", low:65, high:135, manualLow:10, manualHigh:300, hint:"Higher speeds shorten travel within safe step limits."}
        , {key:"accel", title:"Acceleration", low:50, high:150, manualLow:0, manualHigh:250, hint:"Higher values leave the starting point faster."}
        , {key:"brake", title:"Deceleration", low:50, high:150, manualLow:0, manualHigh:250, hint:"Higher values ease into the destination sooner."}
        , {key:"curve", title:"Curvature", low:0, high:150, manualLow:0, manualHigh:250, hint:"Scales all lateral movement. Zero makes a straight line."}
        , {key:"longArc", title:"Long bend", low:0, high:160, manualLow:0, manualHigh:250, hint:"Scales bends on long reaches, fading in from 350 to 600 px."}
        , {key:"smooth", title:"Smoothness", low:0, high:160, manualLow:0, manualHigh:180, hint:"Rounds neighboring bends on reaches of 55 px and up."}
        , {key:"variation", title:"Timing spread", low:0, high:150, manualLow:0, manualHigh:300, hint:"Varies duration and pace around a distance-based center."}
        , {key:"overshootChance", title:"Chance", low:0, high:100, manualLow:0, manualHigh:100, standard:18, unit:"%", hint:"Chance of a correction on eligible reaches of at least 65 px. Zero turns corrections off."}
        , {key:"overshootReach", title:"Reach", low:4, high:14, manualLow:1, manualHigh:40, standard:8, unit:"px", hint:"Nominal forward distance beyond the target. Limited by safe bounds and pixel rounding."}
        , {key:"overshootWidth", title:"Turn width", low:3, high:12, manualLow:1, manualHigh:30, standard:6, unit:"px", hint:"Lateral scale of the correction. The actual width depends on its shape and the available space."}
        , {key:"overshootTime", title:"Extra time", low:60, high:240, manualLow:0, manualHigh:600, standard:120, unit:"ms", hint:"Requested time for the correction. Longer turns may require more time for safe steps."}]
}

LLARS_MotionValueOK(field,value)
{
    return RegExMatch(value,"^[0-9]{1,3}$") && value>=field.manualLow && value<=field.manualHigh
}

LLARS_MotionValueProblem(field)
{
    return field.title . " needs a whole number from " . field.manualLow . " to " . field.manualHigh . " " . LLARS_MotionUnit(field) . "."
}

LLARS_MotionOutsideSlider(field,value)
{
    return value<field.low || value>field.high
}

LLARS_MotionExtendedCount(profile)
{
    if !IsObject(profile)
        return 0
    count := 0
    for _,field in LLARS_MotionFields()
        if LLARS_MotionOutsideSlider(field,profile[field.key])
            count++
    return count
}

LLARS_MotionOriginal()
{
    return "100,100,100,100,100,100,100,100,100,100,100,18,8,6,120"
}

LLARS_MotionEncode(profile)
{
    raw := ""
    for i, f in LLARS_MotionFields()
        raw .= (i=1 ? "" : ",") . profile[f.key]
    return raw
}

LLARS_MotionDecode(raw, ByRef problem)
{
    problem := ""
    values := StrSplit(raw, ",")
    if (values.Length()=11)
        values.Push(18,8,6,120)
    fields := LLARS_MotionFields()
    if (values.Length() != fields.Length())
    {
        problem := "Incomplete movement settings."
        return ""
    }
    result := {}
    for index, field in fields
    {
        n := values[index]
        if !LLARS_MotionValueOK(field,n)
        {
            problem := LLARS_MotionValueProblem(field)
            return ""
        }
        result[field.key] := n + 0
    }
    return result
}

LLARS_MotionRead(file, ByRef problem)
{
    raw := LLARS_ConfigReadFile(file, "NaturalClick", "Movement", LLARS_MotionOriginal())
    ; Convert legacy five-value profiles from duration to speed.
    if RegExMatch(raw, "^(\d{1,3},){4}\d{1,3}$")
    {
        legacy := StrSplit(raw, ",")
        if (legacy[5] >= 75 && legacy[5] <= 150)
            raw := SubStr(raw, 1, InStr(raw, ",", false, 0)) . Round(10000 / legacy[5]) . ",100,100,100,100,100,100"
    }
    result := LLARS_MotionDecode(raw, problem)
    if IsObject(result)
        return result
    return LLARS_MotionDecode(LLARS_MotionOriginal(), ignored)
}

LLARS_ActiveMotion()
{
    global LLARS_CONFIG_FILE
    static profile := ""
    if !IsObject(profile)
        profile := LLARS_MotionRead(LLARS_CONFIG_FILE, problem)
    return profile
}

LLARS_TunedProfile(distance, tuning, targetWidth := 0)
{
    p := LLARS_NaturalMovementProfile(distance, "NaturalClick", targetWidth)
    if (tuning.variation != 100)
    {
        center := (p.minimumDuration + p.maximumDuration) / 2.0
        if (targetWidth >= 4 && targetWidth <= 2000)
            center += Max(-110, Min(240, (Log(1.0 + distance/targetWidth)/Log(2.0)-3.0)*36.0))
        p.duration := center + (p.duration-center)*tuning.variation/100.0
        p.timingExponent := 1.0 + (p.timingExponent-1.0)*tuning.variation/100.0
    }
    p.duration := Min(2700, Max(55, Round(p.duration*100.0/tuning.speed)))
    return p
}

; The normal generator always uses Windows randomness. The separate Launcher
; process can replay a sample sequence while calculating a preview.
LLARS_LabSequence(seed := "")
{
    static state := 0
    if (seed != "")
    {
        state := seed
        return
    }
    state := Mod(48271 * state, 2147483647)
    return state / 2147483647.0
}

; ================================================================
; |     HUMAN RANDOMNESS     -     HUMAN RANDOMNESS              |
; ================================================================
; Uses Windows' system RNG when available instead of relying on AutoHotkey's process-local pseudo-random stream.
LLARS_RandomUInt()
{
	VarSetCapacity(randomBytes, 4, 0)
	status := DllCall("bcrypt\BCryptGenRandom"
		, "Ptr", 0
		, "Ptr", &randomBytes
		, "UInt", 4
		, "UInt", 0x00000002
		, "UInt")

	if (status = 0)
		return NumGet(randomBytes, 0, "UInt")

	Random, fallbackValue, 0, 2147483647
	return (fallbackValue * 2) + Mod(LLARS_NowMS(), 2)
}

; Returns a high-resolution random value in [0, 1).
LLARS_RandomUnit()
{
	global LLARS_LabSample
    if (LLARS_LabSample)
        return LLARS_LabSequence()
    return LLARS_RandomUInt() / 4294967296.0
}

; Remembers a short history per stream and avoids immediately recycling the
; exact same integer values when the available range is wide enough.
LLARS_HumanRememberedInt(value, minimum, maximum, stream := "", avoidRecent := 3)
{
	global LLARS_LabSample
    static histories := {}
    if (LLARS_LabSample)
        return value

	minimum := Round(minimum)
	maximum := Round(maximum)
	value := Round(value)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	rangeSize := maximum - minimum + 1
	if (rangeSize <= 1 || avoidRecent <= 0)
		return value

	; Very small ranges naturally repeat.
	if (rangeSize <= 8)
		return value
	if (rangeSize <= 20 && avoidRecent > 1)
		avoidRecent := 1
	if (avoidRecent >= rangeSize)
		avoidRecent := rangeSize - 1

	if (stream = "")
		stream := minimum . ":" . maximum

	if !histories.HasKey(stream)
		histories[stream] := []

	history := histories[stream]
	attempts := 0
	Loop
	{
		repeated := false
		for _, previousValue in history
		{
			if (value = previousValue)
			{
				repeated := true
				break
			}
		}

		if (!repeated || attempts >= 10)
			break

		value := minimum + Floor(LLARS_RandomUnit() * rangeSize)
		attempts++
	}

	while (history.Length() >= avoidRecent)
		history.RemoveAt(1)

	history.Push(value)
	histories[stream] := history
	return value
}

; Uniform integer selection backed by the system RNG, with optional recent-value avoidance.
LLARS_HumanRandomInt(minimum, maximum, stream := "", avoidRecent := 3)
{
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	rangeSize := maximum - minimum + 1
	if (rangeSize <= 1)
		return minimum

	value := minimum + Floor(LLARS_RandomUnit() * rangeSize)
	return LLARS_HumanRememberedInt(value, minimum, maximum, stream, avoidRecent)
}

 ; Uses averaged random samples for a soft center instead of uniform timing.
LLARS_HumanTiming(minimum, maximum, stream := "", longChance := 0, longMinimum := "", longMaximum := "")
{
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	if (longChance > 0 && longMinimum != "" && longMaximum != "" && LLARS_RandomUnit() < longChance)
		return LLARS_HumanRandomInt(longMinimum, longMaximum, stream . ".Long", 4)

	shape := (LLARS_RandomUnit() + LLARS_RandomUnit() + LLARS_RandomUnit() + LLARS_RandomUnit()) / 4.0
	value := minimum + Round(shape * (maximum - minimum))
	return LLARS_HumanRememberedInt(value, minimum, maximum, stream, 4)
}

 ; Avoids overusing neat 5 ms endings while preserving the configured range.
LLARS_HumanizeTimingEnding(value, minimum, maximum, stream := "")
{
	value := Round(value)
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (Mod(value, 5) != 0 || LLARS_RandomUnit() < 0.01)
		return value

	offset := LLARS_HumanRandomInt(1, 4, stream . ".FineEnding", 2)
	if (LLARS_RandomUnit() < 0.5)
		offset := -offset

	adjusted := value + offset
	if (adjusted < minimum || adjusted > maximum)
		adjusted := value - offset

	if (adjusted < minimum || adjusted > maximum)
		return value

	return adjusted
}

LLARS_BoundedPath(startX, startY, targetX, targetY, boundMinX, boundMinY, boundMaxX, boundMaxY, isDrag, tuning, ByRef failureDetail)
{
    dx := targetX - startX
    dy := targetY - startY
    distance := Sqrt((dx * dx) + (dy * dy))
    if (distance <= 2)
        return ""
    axisX := dx / distance
    axisY := dy / distance
    sideX := -axisY
    sideY := axisX
    ; Give each reach a distinct bounded curvature character instead of
    ; repeating shallow, similarly shaped strokes at every distance.
    ; Correlated wind varies inside that reach; the corridor still narrows
    ; near the exact destination and held dragging remains more restrained.
    shapeCharacter := 0.72 + (0.56 * LLARS_RandomUnit())
    maxLateral := (isDrag ? Min(20.0, 2.5 + distance * 0.0066) : Min(27.0, 3.0 + distance * 0.008)) * shapeCharacter
    windPower := (isDrag ? 1.40 : 1.48) * Min(1.0, distance / 75.0) * Max(0.94, shapeCharacter)
    if IsObject(tuning)
        maxLateral *= tuning.corridor / 100.0
    maxSpeed := 17.0 + Min(6.0, distance / 280.0)
    stepLimit := Min(1200, Ceil(distance / 2.3) + 230)

    points := [{x:startX, y:startY}]
    ; Arc-length values let playback pace an unevenly spaced physics path
    ; by actual traveled distance, without changing any of its coordinates.
    arcLengths := [0.0]
    pathLength := 0.0
    x := startX + 0.0
    y := startY + 0.0
    velocityX := 0.0
    velocityY := 0.0
    windX := 0.0
    windY := 0.0
    slowWindX := 0.0
    slowWindY := 0.0
    ; Every reach has a fixed wind character, while the force still evolves
    ; on every physics update. Avoid holding a single gust for 3-22 steps.
    localNoise := windPower * (0.47 + (0.26 * LLARS_RandomUnit()))
    ; Reduce long-memory lateral drift; retain local variation within each reach.
    slowNoise := windPower * (0.105 + (0.095 * LLARS_RandomUnit()))
    ; Two different wind memories evolve on every physics step. Wind shapes
    ; the curve; the corridor is a safety bound, not an authored spline.

    if IsObject(tuning)
    {
        localNoise *= tuning.fine / 100.0
        slowNoise *= tuning.drift / 100.0
    }
    Loop, %stepLimit%
    {
        toX := targetX - x
        toY := targetY - y
        remaining := Sqrt((toX * toX) + (toY * toY))
        if (remaining <= 1.5)
            break

        progressAlong := ((x - startX) * axisX) + ((y - startY) * axisY)
        lateralOffset := ((x - startX) * sideX) + ((y - startY) * sideY)
        ; A smoothly narrowing corridor suppresses end-of-stroke hooks. It
        ; influences velocity rather than cutting the visual path at a border.
        corridorFade := Min(1.0, Max(0.0, progressAlong / 100.0), Max(0.0, (distance - progressAlong) / 190.0))
        corridor := Max(1.2, maxLateral * corridorFade)

        ; Keep the last approach oriented toward the real pixel. Do not orbit,
        ; overshoot, or snap at the end of a held drag or ordinary movement.
        if (remaining <= 30.0)
        {
            settleFraction := Min(0.55, Max(0.25, remaining / 95.0))
            nextX := x + (toX * settleFraction)
            nextY := y + (toY * settleFraction)
        }
        else
        {
            edgeDistance := Min(x - boundMinX, y - boundMinY, boundMaxX - x, boundMaxY - y)
            edgeFade := Min(1.0, Max(0.0, edgeDistance / 16.0))
            targetFade := Min(1.0, Max(0.0, (remaining - 25.0) / 80.0))
            ; Strongest wind through the middle, quieter at both ends.
            ; This scales forces, not positions, so there is no authored curve.
            startStrength := Min(1.0, Max(0.0, progressAlong / 260.0))
            endStrength := Min(1.0, Max(0.0, (remaining - 95.0) / 260.0))
            windEnvelope := 0.48 + (0.52 * Min(startStrength, endStrength))
            noiseFade := edgeFade * targetFade * windEnvelope
            ; A shorter-memory local acceleration and a weaker long-memory
            ; drift evolve independently, with per-reach random amplitudes.
            slowWindX := (slowWindX * 0.86) + (((2 * LLARS_RandomUnit()) - 1) * slowNoise * noiseFade)
            slowWindY := (slowWindY * 0.86) + (((2 * LLARS_RandomUnit()) - 1) * slowNoise * noiseFade)
            windX := (windX * 0.62) + (((2 * LLARS_RandomUnit()) - 1) * localNoise * noiseFade)
            windY := (windY * 0.62) + (((2 * LLARS_RandomUnit()) - 1) * localNoise * noiseFade)
            gravity := 2.85 + Min(0.55, remaining / 1650.0)
            velocityX := (velocityX * 0.82) + (gravity * toX / remaining) + windX + slowWindX
            velocityY := (velocityY * 0.82) + (gravity * toY / remaining) + windY + slowWindY
            ; Natural wind/momentum carries mid-path curvature; restore gently
            ; only near corridor edges, with strong endpoint correction intact.
            sideVelocity := velocityX * sideX + velocityY * sideY
            if (remaining < 215.0)
            {
                ; Keep the terminal settle controlled near the exact target pixel.
                spring := 0.11
                sideDamping := 0.67
                tetherOffset := lateralOffset * 0.76
            }
            else
            {
                ; Light lateral restoring force throughout the reach limits
                ; prolonged sideways waves; strengthen it only near the edge.
                freeRadius := corridor * 0.72
                edgeRatio := Min(1.0, Max(0.0, (Abs(lateralOffset) - freeRadius) / Max(1.0, corridor - freeRadius)))
                spring := 0.030 + (0.075 * edgeRatio)
                sideDamping := (isDrag ? 0.86 : 0.89) - (0.13 * edgeRatio)
                tetherOffset := lateralOffset
                if (Abs(lateralOffset) > freeRadius)
                    tetherOffset += (lateralOffset < 0 ? -1 : 1) * (Abs(lateralOffset) - freeRadius) * 0.45
            }
            dampedSideVelocity := (sideVelocity * sideDamping) - (tetherOffset * spring)
            if (lateralOffset >= corridor && dampedSideVelocity > 0)
                dampedSideVelocity *= 0.25
            else if (lateralOffset <= -corridor && dampedSideVelocity < 0)
                dampedSideVelocity *= 0.25
            velocityX += (dampedSideVelocity - sideVelocity) * sideX
            velocityY += (dampedSideVelocity - sideVelocity) * sideY
            ; No backward loops while drawing a stroke. This also keeps the
            ; default movement from orbiting as the target approaches.
            forwardSpeed := velocityX * axisX + velocityY * axisY
            if (forwardSpeed < 0.58)
            {
                velocityX += (0.58 - forwardSpeed) * axisX
                velocityY += (0.58 - forwardSpeed) * axisY
            }
            speed := Sqrt((velocityX * velocityX) + (velocityY * velocityY))
            if (speed > maxSpeed)
            {
                velocityX *= maxSpeed / speed
                velocityY *= maxSpeed / speed
            }
            nextX := x + velocityX
            nextY := y + velocityY
        }

        nextX := Min(boundMaxX, Max(boundMinX, nextX))
        nextY := Min(boundMaxY, Max(boundMinY, nextY))
        segmentX := nextX - x
        segmentY := nextY - y
        segmentLength := Sqrt((segmentX * segmentX) + (segmentY * segmentY))
        if (segmentLength > 0.02)
        {
            pathLength += segmentLength
            points.Push({x:nextX, y:nextY})
            arcLengths.Push(pathLength)
            x := nextX
            y := nextY
        }
    }

    finalDx := targetX - x
    finalDy := targetY - y
    finalDistance := Sqrt((finalDx * finalDx) + (finalDy * finalDy))
    if (finalDistance > 2.8)
    {
        failureDetail := "Wind movement failed to converge within its bounded step limit"
        return ""
    }
    if (finalDistance > 0)
    {
        pathLength += finalDistance
        points.Push({x:targetX, y:targetY})
        arcLengths.Push(pathLength)
    }
    ; Gently average lateral bends using neighbouring physics points.
    ; Keep each point's forward position and both endpoints unchanged, so
    ; playback still uses the same reach and exact target coordinates.
    smoothing := IsObject(tuning) ? tuning.smooth / 100.0 : 1.0
    pointCount := points.Length()
    if (pointCount >= 6 && distance >= 55.0)
    {
        roundedPath := [points[1]]
        Loop, % pointCount - 2
        {
            index := A_Index + 1
            previousPoint := points[index - 1]
            currentPoint := points[index]
            nextPoint := points[index + 1]
            previousSide := ((previousPoint.x - startX) * sideX) + ((previousPoint.y - startY) * sideY)
            currentSide := ((currentPoint.x - startX) * sideX) + ((currentPoint.y - startY) * sideY)
            nextSide := ((nextPoint.x - startX) * sideX) + ((nextPoint.y - startY) * sideY)
            endFade := Min(1.0, (index - 1) / 4.0, (pointCount - index) / 6.0)
            blend := (isDrag ? 0.40 : 0.52) * endFade * smoothing
            sideChange := (((previousSide + nextSide) * 0.5) - currentSide) * blend
            correctedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + sideChange * sideX))
            correctedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + sideChange * sideY))
            roundedPath.Push({x:correctedX, y:correctedY})
        }
        roundedPath.Push(points[pointCount])
        points := roundedPath
        ; Finish with a short, gentle five-point lateral filter to soften
        ; small curvature changes without flattening the larger wind bends.
        ; Keep longitudinal positions and both endpoints exactly as generated.
        if (pointCount >= 9 && distance >= 95.0)
        {
            finishedPath := [points[1], points[2]]
            Loop, % pointCount - 4
            {
                index := A_Index + 2
                beforeFar := points[index - 2]
                beforeNear := points[index - 1]
                currentPoint := points[index]
                afterNear := points[index + 1]
                afterFar := points[index + 2]
                beforeFarSide := ((beforeFar.x - startX) * sideX) + ((beforeFar.y - startY) * sideY)
                beforeNearSide := ((beforeNear.x - startX) * sideX) + ((beforeNear.y - startY) * sideY)
                currentSide := ((currentPoint.x - startX) * sideX) + ((currentPoint.y - startY) * sideY)
                afterNearSide := ((afterNear.x - startX) * sideX) + ((afterNear.y - startY) * sideY)
                afterFarSide := ((afterFar.x - startX) * sideX) + ((afterFar.y - startY) * sideY)
                smoothSide := (beforeFarSide + (4.0 * beforeNearSide) + (6.0 * currentSide) + (4.0 * afterNearSide) + afterFarSide) / 16.0
                endFade := Min(1.0, (index - 1) / 6.0, (pointCount - index) / 8.0)
                blend := (isDrag ? 0.44 : 0.54) * endFade * smoothing
                sideChange := Max(-0.95, Min(0.95, (smoothSide - currentSide) * blend))
                correctedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + sideChange * sideX))
                correctedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + sideChange * sideY))
                finishedPath.Push({x:correctedX, y:correctedY})
            }
            finishedPath.Push(points[pointCount - 1])
            finishedPath.Push(points[pointCount])
            points := finishedPath
        }
        ; Recompute arc lengths once after all lateral shaping, so the
        ; distance-based playback clock follows the final stored geometry.
        arcLengths := [0.0]
        pathLength := 0.0
        previousPoint := points[1]
        for pointIndex, currentPoint in points
        {
            if (pointIndex = 1)
                continue
            deltaX := currentPoint.x - previousPoint.x
            deltaY := currentPoint.y - previousPoint.y
            pathLength += Sqrt((deltaX * deltaX) + (deltaY * deltaY))
            arcLengths.Push(pathLength)
            previousPoint := currentPoint
        }
    }
    ; For short-to-medium point reaches, the last-30px settle and the
    ; long-reach wind fade can leave almost no pixel-visible curvature.
    ; Give these movements a small, per-reach asymmetric lateral component
    ; that vanishes at the exact endpoints, remains full through 205px, and
    ; fades out by 350px. Do not modify held-button drag geometry.
    if (!isDrag && distance < 350.0 && pointCount >= 3)
    {
        shortFade := Min(1.0, Max(0.0, (350.0 - distance) / 145.0))
        shortAmplitude := Min(6.4, 0.65 + (distance * 0.075)) * shortFade
            * (0.52 + (0.75 * LLARS_RandomUnit()))
        if IsObject(tuning)
            shortAmplitude *= tuning.bend / 100.0
        shortDirection := (LLARS_RandomUnit() < 0.50) ? -1.0 : 1.0
        earlyScale := 0.75 + (0.50 * LLARS_RandomUnit())
        lateScale := 0.75 + (0.50 * LLARS_RandomUnit())
        ; Occasional smaller opposite-side correction; not every short
        ; movement is forced to have the same one-sided arc.
        if (LLARS_RandomUnit() < 0.12)
            lateScale := -(0.30 + (0.25 * LLARS_RandomUnit()))
        shortCurvedPoints := [points[1]]
        Loop, % pointCount - 2
        {
            index := A_Index + 1
            currentPoint := points[index]
            along := ((currentPoint.x - startX) * axisX) + ((currentPoint.y - startY) * axisY)
            progress := Min(1.0, Max(0.0, along / distance))
            rest := 1.0 - progress
            ; Two independent, smoothly joined early/late bend weights.
            ; Their derivatives are finite and the offsets vanish at t=0,1.
            earlyWeight := 3.375 * progress * rest * rest
            lateWeight := 3.375 * progress * progress * rest
            sideShift := shortDirection * shortAmplitude
                * ((earlyScale * earlyWeight) + (lateScale * lateWeight))
            ; Reduce the perpendicular offset BEFORE applying it at an
            ; edge. Per-axis clipping could otherwise alter forward travel.
            shiftSign := (sideShift < 0) ? -1.0 : 1.0
            signedSideX := sideX * shiftSign
            signedSideY := sideY * shiftSign
            availableSide := 1000000.0
            if (signedSideX > 0.000001)
                availableSide := Min(availableSide, (boundMaxX - currentPoint.x) / signedSideX)
            else if (signedSideX < -0.000001)
                availableSide := Min(availableSide, (currentPoint.x - boundMinX) / -signedSideX)
            if (signedSideY > 0.000001)
                availableSide := Min(availableSide, (boundMaxY - currentPoint.y) / signedSideY)
            else if (signedSideY < -0.000001)
                availableSide := Min(availableSide, (currentPoint.y - boundMinY) / -signedSideY)
            sideShift := shiftSign * Min(Abs(sideShift), Max(0.0, availableSide))
            curvedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + (sideShift * sideX)))
            curvedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + (sideShift * sideY)))
            shortCurvedPoints.Push({x:curvedX, y:curvedY})
        }
        shortCurvedPoints.Push(points[pointCount])
        points := shortCurvedPoints
        ; Playback samples arc length, so use the final, shaped geometry.
        arcLengths := [0.0]
        pathLength := 0.0
        previousPoint := points[1]
        for pointIndex, currentPoint in points
        {
            if (pointIndex = 1)
                continue
            deltaX := currentPoint.x - previousPoint.x
            deltaY := currentPoint.y - previousPoint.y
            pathLength += Sqrt((deltaX * deltaX) + (deltaY * deltaY))
            arcLengths.Push(pathLength)
            previousPoint := currentPoint
        }
    }
    ; Scale only the perpendicular component. Endpoints stay exact.
    if IsObject(tuning)
    {
        farWeight := Min(1.0, Max(0.0, (distance-350.0)/250.0))
        factor := tuning.curve/100.0 * (1.0 + farWeight*(tuning.longArc/100.0-1.0))
        ; Keep the shortest reaches inside the original length envelope.
        if (distance < 55 && factor > 1)
            factor := 1.0 + (factor-1.0)*distance/55.0
        if (factor != 1.0)
        {
            arcLengths := [0.0]
            pathLength := 0.0
            prev := points[1]
            for idx, pt in points
            {
                if (idx = 1)
                    continue
                if (idx < pointCount)
                {
                    lateral := (pt.x-startX)*sideX + (pt.y-startY)*sideY
                    shift := lateral * (factor-1.0)
                    pt.x := Min(boundMaxX, Max(boundMinX, pt.x+sideX*shift))
                    pt.y := Min(boundMaxY, Max(boundMinY, pt.y+sideY*shift))
                }
                pathLength += Sqrt((pt.x-prev.x)**2 + (pt.y-prev.y)**2)
                arcLengths.Push(pathLength)
                prev := pt
            }
        }
    }
    if (pathLength < distance * 0.95 || pathLength > distance * 1.90 || points.Length() < 2)
    {
        failureDetail := "Wind movement exceeded the allowed path envelope"
        return ""
    }
    return {points:points, totalLength:pathLength, arcLengths:arcLengths, tuning:tuning, bounds:[boundMinX,boundMinY,boundMaxX,boundMaxY]}
}

LLARS_MotionDefault(field)
{
    return field.HasKey("standard") ? field.standard : 100
}

LLARS_MotionUnit(field)
{
    return field.HasKey("unit") ? field.unit : "%"
}

LLARS_OvershootPointInBounds(point,bounds)
{
    return point.x>=bounds[1] && point.y>=bounds[2] && point.x<=bounds[3] && point.y<=bounds[4]
}

LLARS_OvershootAppend(points,lengths,ByRef length,point)
{
    prior := points[points.Length()]
    step := Sqrt((point.x-prior.x)**2+(point.y-prior.y)**2)
    if (step>0.000001)
    {
        length += step
        points.Push(point)
        lengths.Push(length)
    }
}

LLARS_OvershootShapeNames()
{
    return ["C-turn","Outward hook","Cross-axis","Narrow return","Double reach","S-sweep","Late hook","Cross-back"]
}

LLARS_OvershootShapeName(shape)
{
    names := LLARS_OvershootShapeNames()
    return names.HasKey(shape) ? names[shape] : "Direct"
}

; Target-local geometry starts with a forward tangent and ends at the target.
LLARS_OvershootShapePoint(shape,theta)
{
    c := Cos(theta), s := Sin(theta)
    u := (1+c)/2
    if (shape=2)
        return {forward:s,lateral:u+s*s}
    if (shape=3)
        return {forward:s,lateral:u-1.25*s*s}
    if (shape=4)
        return {forward:s,lateral:u*u*u}
    if (shape=5)
        return {forward:s*(1-0.68*s*s)/(2/(3*Sqrt(3*0.68))),lateral:u}
    if (shape=6)
        return {forward:s,lateral:u+1.25*s*s*c}
    if (shape=7)
        return {forward:s,lateral:u+2.6*s*s*(1-u)**2}
    if (shape=8)
        return {forward:s,lateral:u-1.2*s*s*(1+c)+1.2*s*s*(1-u)**2}
    return {forward:s,lateral:u}
}

LLARS_OvershootEntrySpan(shape,span)
{
    return shape=4 ? Min(span,Max(3.8,span*0.42)) : span
}

LLARS_OvershootCorrection(path,distance,tuning,exampleShape:=0)
{
    points := path.points
    n := points.Length()
    target := points[n], start := points[1]
    ux := (target.x-start.x)/distance, uy := (target.y-start.y)/distance
    sx := -uy, sy := ux
    reach := tuning.overshootReach*(0.80+0.40*LLARS_RandomUnit())
    side := LLARS_RandomUnit()<0.5 ? -1 : 1
    span := tuning.overshootWidth*(1.65+0.30*LLARS_RandomUnit())
    shapeNames := LLARS_OvershootShapeNames(), shapeCount := shapeNames.Length()
    shape := Min(shapeCount,1+Floor(LLARS_RandomUnit()*shapeCount))
    if (exampleShape>=1 && exampleShape<=shapeCount)
        shape := exampleShape
    span := LLARS_OvershootEntrySpan(shape,span)
    lateral := side*span
    blend := Min(distance*0.72,Max(36,3*reach+2*span+12))
    begin := Max(0,path.totalLength-blend)
    blend := path.totalLength-begin
    bounds := IsObject(path.returnBounds) ? path.returnBounds : path.bounds
    out := [start], lengths := [0.0], length := 0.0
    ; Blend into the forward tangent of the correction. Preserve the
    ; rest of the wind path; sample the join densely before resampling for playback.
    Loop, % n-1
    {
        i := A_Index+1
        point := points[i]
        lastArc := path.arcLengths[i-1], nextArc := path.arcLengths[i]
        if (nextArc<=begin)
        {
            LLARS_OvershootAppend(out,lengths,length,point)
            continue
        }
        segment := nextArc-lastArc
        if (segment<=0)
            continue
        fromArc := Max(begin,lastArc)
        pieces := Max(1,Ceil(nextArc-fromArc))
        Loop, % pieces+1
        {
            arc := fromArc+(nextArc-fromArc)*(A_Index-1)/pieces
            f := (arc-lastArc)/segment
            prior := points[i-1]
            bx := prior.x+(point.x-prior.x)*f
            by := prior.y+(point.y-prior.y)*f
            t := Min(1,Max(0,(arc-begin)/blend))
            weight := t**3*(10+t*(-15+6*t))
            along := -blend*(1-t)
            ix := target.x+ux*along+sx*lateral
            iy := target.y+uy*along+sy*lateral
            shifted := {x:bx+(ix-bx)*weight,y:by+(iy-by)*weight}
            if !LLARS_OvershootPointInBounds(shifted,bounds)
                return ""
            LLARS_OvershootAppend(out,lengths,length,shifted)
        }
    }
    if (out.Length()<2)
        return ""
    entryIndex := out.Length(), entryLength := length
    ; Each return travels beyond the target plane and then settles back.
    ; Sample the continuous curve before converting to actual cursor points.
    Loop, 64
    {
        theta := A_Index*3.141592653589793/64
        curve := LLARS_OvershootShapePoint(shape,theta)
        forward := reach*curve.forward
        offset := lateral*curve.lateral
        point := A_Index=64 ? target : {x:target.x+ux*forward+sx*offset,y:target.y+uy*forward+sy*offset}
        if !LLARS_OvershootPointInBounds(point,bounds)
            return ""
        LLARS_OvershootAppend(out,lengths,length,point)
    }
    if (length>distance*1.90 || length<distance*0.95 || entryLength>=length)
        return ""
    arcLength := length-entryLength
    arcSlots := Max(8,Ceil(arcLength*2.05/2.4)+2)
    return {points:out,arcLengths:lengths,totalLength:length,tuning:tuning,bounds:path.bounds
        ,returnIndex:entryIndex,returnLength:entryLength,returnDuration:Max(tuning.overshootTime,6*arcSlots),returnMinSlots:arcSlots,returnShape:shape}
}

LLARS_ReturnExtent(plan,start,end,distance,shape:=0)
{
    ux := (end.x-start.x)/distance, uy := (end.y-start.y)/distance
    index := plan.returnSlot
    if (index<1 || index>=plan.points.Length())
        return ""
    entry := plan.points[index]
    lateral := (entry.y-end.y)*ux-(entry.x-end.x)*uy
    if (Abs(lateral)<2.5)
        return ""
    prior := index>1 ? plan.points[index-1] : start
    if (Sqrt((entry.x-prior.x)**2+(entry.y-prior.y)**2)>4.5)
        return ""
    prior := entry
    changes := 0, farthest := 0, apex := 0
    side := lateral<0 ? -1 : 1
    outside := Abs(lateral), opposite := 0.0, outsideIndex := index
    phase := 0, peak := 0.0, trough := 0.0, crossed := false, crossedBack := false
    Loop, % plan.points.Length()-index
    {
        i := index+A_Index
        pt := plan.points[i]
        jump := Sqrt((pt.x-prior.x)**2+(pt.y-prior.y)**2)
        if (jump>4.5)
            return ""
        if (jump>0)
            changes++
        forward := (pt.x-end.x)*ux+(pt.y-end.y)*uy
        offset := side*((pt.y-end.y)*ux-(pt.x-end.x)*uy)
        if (offset>outside)
            outside := offset, outsideIndex := i
        opposite := Max(opposite,-offset)
        if (offset<=-1)
            crossed := true
        else if (crossed && offset>=1 && forward>=1)
            crossedBack := true
        if (phase=0)
        {
            peak := Max(peak,forward)
            if (peak>=2 && forward<=peak-1)
                phase := 1, trough := forward
        }
        else if (phase=1)
        {
            trough := Min(trough,forward)
            if (forward>=trough+1 && forward>=2)
                phase := 2
        }
        if (forward>farthest)
            farthest := forward, apex := i
        prior := pt
    }
    if (changes<6 || farthest<2 || apex<=index || apex>=plan.points.Length())
        return ""
    ; Reject a correction if pixel rounding destroys its distinguishing geometry.
    if ((shape=2 && outside<Abs(lateral)+1) || (shape=3 && opposite<1))
        return ""
    if ((shape=5 && phase!=2) || (shape=6 && (outside<Abs(lateral)+1 || opposite<1))
        || (shape=7 && (outside<Abs(lateral)+1 || outsideIndex<=apex)) || (shape=8 && !crossedBack))
        return ""
    Loop, % index
    {
        pt := plan.points[A_Index]
        if ((pt.x-end.x)*ux+(pt.y-end.y)*uy>farthest)
            return ""
    }
    return {px:farthest,index:apex+1,start:index+1}
}

; A complete plan is validated before either stroke is sent. If it does not
; fit the bounds or point budget, retain the ordinary exact approach.
LLARS_ClickMovementPlan(path,distance,profile,tuning,allowReturn,ByRef why,exampleShape:=0)
{
    eligible := allowReturn && distance>=65
    selected := eligible && tuning.overshootChance>0 && LLARS_RandomUnit()<tuning.overshootChance/100.0
    if (selected)
    {
        curved := LLARS_OvershootCorrection(path,distance,tuning,exampleShape)
        if IsObject(curved)
        {
            baseMs := LLARS_WindMouseFeasibleDuration(path,distance,profile.duration)
            ms := Min(2700,Max(180,baseMs+curved.returnDuration))
            plan := LLARS_WindMouseSafePlaybackPlan(curved,distance,ms,profile.timingExponent,profile.paceBlend,why)
            if IsObject(plan)
            {
                extent := LLARS_ReturnExtent(plan,path.points[1],path.points[path.points.Length()],distance,curved.returnShape)
                if IsObject(extent)
                    return {plan:plan,ms:ms,eligible:eligible,selected:true,overshoot:true,extent:extent.px,apex:extent.index,correctionStart:extent.start,returnShape:curved.returnShape}
            }
        }
    }
    ms := LLARS_WindMouseFeasibleDuration(path,distance,profile.duration)
    plan := LLARS_WindMouseSafePlaybackPlan(path,distance,ms,profile.timingExponent,profile.paceBlend,why)
    if !IsObject(plan)
        return ""
    return {plan:plan,ms:ms,eligible:eligible,selected:selected,overshoot:false,extent:0,apex:0,correctionStart:0,returnShape:0}
}

; Blend minimum-jerk timing with a small amount of cubic ease for short
; reaches. An asymmetric time warp gives each stroke a controlled pace,
; while both endpoints retain zero first derivative. The generated wind
; trajectory itself is not replaced by an artificial spline.
LLARS_WindMouseSmoothProgress(t, timingExponent := 1.0, paceBlend := 0.60)
{
    if (t <= 0)
        return 0.0
    if (t >= 1)
        return 1.0
    skew := Min(0.18, Max(-0.18, (1.0 - timingExponent) * 0.38))
    u := t + (skew * t * (1.0 - t))
    u := Min(1.0, Max(0.0, u))
    minimumJerk := (u ** 3) * (10.0 + u * (-15.0 + 6.0 * u))
    cubicEase := (u ** 2) * (3.0 - 2.0 * u)
    jerkWeight := Min(0.96, Max(0.72, 0.67 + (0.34 * paceBlend)))
    return (minimumJerk * jerkWeight) + (cubicEase * (1.0 - jerkWeight))
}

; Travel equal distances along the wind-generated path for equal increments
; of smoothed progress. Geometry stays wind-driven, while timing is no longer
; distorted by the variable length of the physics solver's individual steps.
; A binary search keeps long paths inexpensive even with many cursor updates.
LLARS_WindMousePlaybackPoint(trajectory, slot, totalSlots, timingExponent := 1.0, paceBlend := 0.60, returnSlot := 0)
{
    if (!IsObject(trajectory) || !IsObject(trajectory.points))
        return ""
    rawSteps := trajectory.points.Length() - 1
    if (rawSteps < 1 || totalSlots < 1 || slot < 1 || slot > totalSlots)
        return ""
    if (slot = totalSlots)
        return trajectory.points[rawSteps + 1]
    returning := returnSlot>0 && slot>returnSlot
    if (returnSlot>0 && slot=returnSlot)
    {
        miss := trajectory.points[trajectory.returnIndex]
        return {x:Round(miss.x),y:Round(miss.y)}
    }
    t := returning ? (slot-returnSlot)/(totalSlots-returnSlot) : slot/(returnSlot>0 ? returnSlot : totalSlots)
    phaseT := t
    if (!returning && IsObject(trajectory.tuning))
    {
        tune := trajectory.tuning
        t += t*(1.0-t)*((tune.accel-100)*(1.0-t) + (tune.brake-100)*t)/250.0
    }
    progress := returning ? LLARS_WindMouseSmoothProgress(t,1.0,0.82) : LLARS_WindMouseSmoothProgress(t,timingExponent,paceBlend)
    if (returnSlot>0)
    {
        approachRate := trajectory.returnLength/returnSlot
        turnRate := (trajectory.totalLength-trajectory.returnLength)/(totalSlots-returnSlot)
        joinRate := Min(0.55*approachRate,0.65*turnRate)
        weight := joinRate/(2*(returning ? turnRate : approachRate))
        ease := returning ? (2*phaseT-phaseT**2) : phaseT**2
        progress := (1-weight)*progress+weight*ease
    }
    if (IsObject(trajectory.arcLengths) && trajectory.arcLengths.Length() = rawSteps + 1
        && trajectory.totalLength > 0)
    {
        if (returnSlot>0)
            desiredDistance := returning ? trajectory.returnLength+progress*(trajectory.totalLength-trajectory.returnLength) : progress*trajectory.returnLength
        else
            desiredDistance := progress*trajectory.totalLength
        low := 1
        high := rawSteps
        while (low < high)
        {
            middle := Floor((low + high) / 2)
            if (trajectory.arcLengths[middle + 1] < desiredDistance)
                low := middle + 1
            else
                high := middle
        }
        firstIndex := low
        lengthA := trajectory.arcLengths[firstIndex]
        segmentLength := trajectory.arcLengths[firstIndex + 1] - lengthA
        fraction := segmentLength > 0 ? (desiredDistance - lengthA) / segmentLength : 0.0
    }
    else
    {
        ; Support older in-memory path objects that do not expose arc length.
        position := progress * rawSteps
        firstIndex := Min(rawSteps, Floor(position) + 1)
        fraction := position - (firstIndex - 1)
    }
    fraction := Min(1.0, Max(0.0, fraction))
    pointA := trajectory.points[firstIndex]
    pointB := trajectory.points[firstIndex + 1]
    if (!IsObject(pointA) || !IsObject(pointB))
        return ""
    return {x:Round(pointA.x + ((pointB.x - pointA.x) * fraction))
        , y:Round(pointA.y + ((pointB.y - pointA.y) * fraction))}
}

; Ensure a planned movement has room for safe, evenly spaced cursor updates.
; This is a lower bound, not a guarantee: the validated playback planner still
; checks actual maximum step size before any AHI input is dispatched.
LLARS_WindMouseFeasibleDuration(trajectory, distance, requestedDuration, durationCap := 2700)
{
    if (!IsObject(trajectory) || trajectory.totalLength <= 0)
        return requestedDuration
    maxJump := Min(28.0, 12.0 + (distance / 180.0))
    ; A minimum-jerk stroke has a higher central speed than linear playback.
    neededSlots := Ceil((trajectory.totalLength / maxJump) * 2.05) + 2
    requiredMs := 6 * neededSlots
    return Min(durationCap, Max(requestedDuration, requiredMs))
}

; Construct a sequence of actual contiguous cursor updates before moving. Unlike
; wall-clock catch-up, an overdue frame can never skip across the simulated path.
; If this route cannot be sent within a reasonable point budget, fail closed.
LLARS_WindMouseSafePlaybackPlan(trajectory, distance, duration, exponent, paceBlend, ByRef failureDetail := "")
{
    failureDetail := ""
    if (!IsObject(trajectory) || !IsObject(trajectory.points) || trajectory.totalLength <= 0)
    {
        failureDetail := "The trajectory has no usable movement points"
        return ""
    }
    ; Keep the bounded global step limit as the safe fallback. Only
    ; subdivide the final ~34px if the duration permits extra updates.
    maxJump := Min(28.0, 12.0 + (distance / 180.0))
    maxSlots := Min(340, Max(6, Floor(duration / 6.0)))
    slots := Max(6, Ceil(trajectory.totalLength / (maxJump * 0.72)))
    if (trajectory.returnIndex)
        slots := Min(maxSlots, Max(6,Ceil(trajectory.returnLength/(maxJump*0.72)))+trajectory.returnMinSlots)
    if (slots > maxSlots)
    {
        failureDetail := "The requested duration is too short for safe cursor steps"
        return ""
    }
    finalPoint := trajectory.points[trajectory.points.Length()]

    Loop, 9
    {
        if (trajectory.returnIndex && A_Index=9)
            slots := maxSlots
        basePoints := []
        previousX := trajectory.points[1].x
        previousY := trajectory.points[1].y
        largestJump := 0.0
        returnSlot := 0
        if (trajectory.returnIndex)
        {
            if (slots<trajectory.returnMinSlots+6)
                return ""
            returnSlots := Max(trajectory.returnMinSlots,Min(slots-6,Round(slots*trajectory.returnDuration/duration)))
            returnSlot := slots-returnSlots
        }
        Loop, %slots%
        {
            position := LLARS_WindMousePlaybackPoint(trajectory, A_Index, slots, exponent, paceBlend, returnSlot)
            if !IsObject(position)
            {
                failureDetail := "Could not sample the trajectory"
                return ""
            }
            stepX := position.x - previousX
            stepY := position.y - previousY
            stepDistance := Sqrt((stepX * stepX) + (stepY * stepY))
            largestJump := Max(largestJump, stepDistance)
            basePoints.Push(position)
            previousX := position.x
            previousY := position.y
        }
        if (largestJump <= maxJump)
        {
            if (returnSlot)
            {
                candidate := {points:basePoints, slots:basePoints.Length(), maxJump:maxJump, largestJump:largestJump
                    ,terminalRefined:false,returnSlot:returnSlot}
                if IsObject(LLARS_ReturnExtent(candidate,trajectory.points[1],finalPoint,distance,trajectory.returnShape))
                    return candidate
                if (slots>=maxSlots)
                    break
                slots := Min(maxSlots,Max(slots+1,Ceil(slots*1.25)))
                continue
            }
            if (duration < 240)
                return {points:basePoints, slots:basePoints.Length(), maxJump:maxJump, largestJump:largestJump
                    ,terminalRefined:false,returnSlot:0}
            refined := []
            previousX := trajectory.points[1].x
            previousY := trajectory.points[1].y
            refinedLargest := 0.0
            refinedTailLargest := 0.0
            for _, position in basePoints
            {
                segmentX := position.x - previousX
                segmentY := position.y - previousY
                segmentDistance := Sqrt((segmentX * segmentX) + (segmentY * segmentY))
                beforeDist := Sqrt(((finalPoint.x - previousX) ** 2) + ((finalPoint.y - previousY) ** 2))
                afterDist := Sqrt(((finalPoint.x - position.x) ** 2) + ((finalPoint.y - position.y) ** 2))
                tailStep := (Min(beforeDist, afterDist) <= 34)
                pieces := tailStep ? Max(1, Ceil(segmentDistance / 2.6)) : 1
                segmentStartX := previousX
                segmentStartY := previousY
                Loop, %pieces%
                {
                    fraction := A_Index / pieces
                    nextX := Round(segmentStartX + (segmentX * fraction))
                    nextY := Round(segmentStartY + (segmentY * fraction))
                    stepX := nextX - previousX
                    stepY := nextY - previousY
                    stepDistance := Sqrt((stepX * stepX) + (stepY * stepY))
                    if (stepDistance <= 0)
                        continue
                    refinedLargest := Max(refinedLargest, stepDistance)
                    if (tailStep)
                        refinedTailLargest := Max(refinedTailLargest, stepDistance)
                    refined.Push({x:nextX, y:nextY})
                    previousX := nextX
                    previousY := nextY
                }
            }
            if (refined.Length() > 0 && refined.Length() <= maxSlots
                && refinedLargest <= maxJump && refinedTailLargest <= 4.5)
                return {points:refined, slots:refined.Length(), maxJump:maxJump, largestJump:refinedLargest
                    , largestTerminalJump:refinedTailLargest, terminalRefined:true}
            ; Never reject a valid path just because its
            ; duration had insufficient room for additional terminal points.
            return {points:basePoints, slots:basePoints.Length(), maxJump:maxJump, largestJump:largestJump, terminalRefined:false}
        }
        if (trajectory.returnIndex && slots>=maxSlots)
            break
        slots := Max(slots + 1, Ceil(slots * (largestJump / maxJump) * 1.10))
        if (trajectory.returnIndex)
            slots := Min(maxSlots,slots)
        if (slots > maxSlots)
            break
    }
    failureDetail := "The safe playback point budget could not bound every cursor step"
    return ""
}

; Compresses very long travel estimates gradually, instead of snapping every
; long reach to the same hard limit. Below the knee, original short-move
; durations are unchanged; the hard limit remains the final safety boundary.
LLARS_NaturalMovementSoftLimit(value)
{
    knee := 850.0
    if (value <= knee)
        return Round(value)
    ; The gradual asymptote is below the safety cap, leaving room for natural
    ; per-movement timing variation and input transport overhead.
    return Round(knee + (1750.0 * (1.0 - Exp((knee - value) / 2150.0))))
}

; Builds a bounded distance-aware timing profile for the wind path.
; The playback sampler blends minimum-jerk and cubic easing; individual paths
; retain correlated wind and the final position retains its exact check.
LLARS_NaturalMovementProfile(distance, stream := "NaturalClick", targetWidth := 0)
{
	if (distance < 0)
		distance := 0

	; Transport speed rises with distance without making long reaches too fast.
	preferredBallisticSpeed := 600 + (22 * Sqrt(distance))

	; Short corrections can still be brisk, but bias them slightly away from the fastest tail.
	distanceFactor := distance / 1800.0
	if (distanceFactor < 0)
		distanceFactor := 0
	if (distanceFactor > 1)
		distanceFactor := 1
	minimumSpeedMultiplier := 0.72
	maximumSpeedMultiplier := 1.18 - (0.24 * distanceFactor)
	speedShape := 1.12 + (1.45 * distanceFactor)
	speedRoll := LLARS_RandomUnit() ** speedShape
	speedMultiplier := minimumSpeedMultiplier + ((maximumSpeedMultiplier - minimumSpeedMultiplier) * speedRoll)
	ballisticSpeed := preferredBallisticSpeed * speedMultiplier

	; Vary travel and correction proportions so equal-distance moves do not share a pace.
	ballisticDistanceFraction := 0.89 + (LLARS_RandomUnit() * 0.06)
	ballisticTimeFraction := 0.55 + (LLARS_RandomUnit() * 0.11)
	timingJitter := 0.96 + (LLARS_RandomUnit() * 0.08)

	duration := Round((((distance * ballisticDistanceFraction) / ballisticSpeed) * 1000) / ballisticTimeFraction * timingJitter)

	; Slow medium/long reaches progressively while preserving per-call variation.
	distanceSlowdownFactor := (distance - 300) / 1500.0
	if (distanceSlowdownFactor < 0)
		distanceSlowdownFactor := 0
	if (distanceSlowdownFactor > 1)
		distanceSlowdownFactor := 1
	distanceSlowdownStrength := (0.62 * distanceSlowdownFactor) + (0.64 * (distanceSlowdownFactor ** 1.5))
	distanceSlowdownMultiplier := 1.12 + distanceSlowdownStrength
	duration := Round(duration * distanceSlowdownMultiplier)

	; Add small timing jitter so similar profiles do not end on repeated values.
	fineTimingRange := Round(duration * 0.025)
	if (fineTimingRange < 7)
		fineTimingRange := 7
	if (fineTimingRange > 43)
		fineTimingRange := 43
	fineTimingJitter := LLARS_HumanRandomInt(-fineTimingRange, fineTimingRange, stream . ".FineTiming", 10)
	duration += fineTimingJitter

    ; Target width is optional. Only apply a Fitts-style difficulty term when
    ; the caller actually knows a reliable clickable width, never by guessing
    ; dimensions from the target coordinate or the game window.
    if (targetWidth >= 4 && targetWidth <= 2000)
    {
        difficulty := Log(1.0 + distance / targetWidth) / Log(2.0)
        duration += Round(Max(-110, Min(240, (difficulty - 3.0) * 36.0)))
    }

    ; Keep distance-aware variability, using a continuous long-reach limit
    ; instead of setting every overlong duration to 2700ms.
    ; A second per-call roll ensures even very long reaches do not repeatedly
    ; select the same duration near the ceiling.
    longReachBlend := Min(1.0, Max(0.0, (distance - 650.0) / 1200.0))
    duration := LLARS_NaturalMovementSoftLimit(duration)
    if (longReachBlend > 0)
        duration += Round(longReachBlend * LLARS_HumanRandomInt(-155, 100, stream . ".LongReachTiming", 6))

    ; The planned movement duration is capped at 2700ms to leave room
    ; for input delivery and final target checks. This is not a fixed pace.
    ; The anti-AFK short move retains its more restrictive 1600ms cap.
	if (stream = "AntiAFKShortMove")
		durationCap := 1600
	else
		durationCap := 2700
    ; A few-pixel reach also needs a per-call duration: do not force every
    ; micro movement to the same 55ms floor. The <=2px exact-move path is
    ; intentionally separate and still uses direct cursor verification.
    if (distance < 25 && duration < 55)
        duration := LLARS_HumanRandomInt(55, 74, stream . ".MicroReachTiming", 6)
	if (duration < 55)
		duration := 55
	if (duration > durationCap)
		duration := durationCap
	duration := LLARS_HumanizeTimingEnding(duration, 55, durationCap, stream . ".Movement")

	; Keep meaningful timing bounds available without forcing the selected duration into fixed buckets or rounded-looking values.
	fastestBallisticSpeed := preferredBallisticSpeed * maximumSpeedMultiplier
	slowestBallisticSpeed := preferredBallisticSpeed * minimumSpeedMultiplier
	minimumDuration := Round((((distance * 0.89) / fastestBallisticSpeed) * 1000) / 0.66 * 0.96)
	maximumDuration := Round((((distance * 0.95) / slowestBallisticSpeed) * 1000) / 0.55 * 1.04)
	minimumDuration := LLARS_NaturalMovementSoftLimit(Round(minimumDuration * distanceSlowdownMultiplier))
	maximumDuration := LLARS_NaturalMovementSoftLimit(Round(maximumDuration * distanceSlowdownMultiplier))
    minimumDuration -= Round(155 * longReachBlend)
    maximumDuration += Round(100 * longReachBlend)
	if (minimumDuration < 55)
		minimumDuration := 55
	if (minimumDuration > durationCap)
		minimumDuration := durationCap
	if (maximumDuration > durationCap)
		maximumDuration := durationCap
    if (distance < 25)
        maximumDuration := Max(maximumDuration, 74)

    ; Retain the original per-movement pace variability as well as its
    ; distance-aware duration; use it for time-to-trajectory sampling only.
    timingExponentPercent := LLARS_HumanRandomInt(82, 118, stream . ".TimingCurve", 6)
    timingExponent := timingExponentPercent / 100.0
    paceBlend := 0.43 + (0.42 * Min(1.0, distance / 1200.0))
    return {duration:duration
        , minimumDuration:minimumDuration
        , maximumDuration:maximumDuration
        , timingExponent:timingExponent
        , paceBlend:paceBlend}
}

