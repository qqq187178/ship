crazytankMath = {
	fire_angle = {
		{[1] = {-5, -10}, [2] = {-5, -10}},
		{[1] = {-10, -5}, [2] = {-10, -5}},
	}
}

function crazytankMath:getTankAreaAndPosById(id)
	return math.floor(id / 10), math.floor(id % 10)
end

function crazytankMath:getFireAngle(attacker_area, attacker_pos, defender_area, defender_pos)
	local angle = self.fire_angle[attacker_area][attacker_pos][defender_pos]
	local targetFrame = 6
	if angle == -5 then
		if attacker_area == 1 then
			targetFrame = 6
		elseif attacker_area == 2 then
			targetFrame = 4
		end
	elseif angle == -10 then
		if attacker_area == 1 then
			targetFrame = 9
		elseif attacker_area == 2 then
			targetFrame = 10
		end
	end
	return angle, targetFrame
end

function crazytankMath:getAngle(p1, p2)
 	local deltax = p2.x - p1.x
 	local deltay = p2.y - p1.y
 	
 	local angle = 0
 	if deltax > 0 and deltay > 0 then
 		angle = math.atan(math.abs(deltay / deltax))
 	elseif deltax < 0 and deltay > 0 then
 		angle = math.pi - math.atan(math.abs(deltay / deltax))
 	elseif deltax < 0 and deltay < 0 then
 		angle = math.pi + math.atan(math.abs(deltay / deltax))
 	elseif deltax > 0 and deltay < 0 then
 		angle = 2 * math.pi - math.atan(math.abs(deltay / deltax))
 	end

 	return math.deg(2 * math.pi - angle)
end