function XE_moveTo(sp, posTb, time, callFun, dealy)
	local time=time or 0.1
	local acArr=CCArray:create()

	if dealy then
		local acDelay = CCDelayTime:create(dealy)
		acArr:addObject(acDelay)
	end

    local moveTo=CCMoveTo:create(time,posTb)
	acArr:addObject(moveTo)

	if callFun then
		local callFunc=CCCallFunc:create(callFun)
		acArr:addObject(callFunc)
	end
	local seq=CCSequence:create(acArr)
	sp:runAction(seq)
end

-- 加速移动
function XE_moveInOutTo(sp, posTb, time, callFun, dealy)
	local time=time or 0.1
	local acArr=CCArray:create()

	if dealy then
		local acDelay = CCDelayTime:create(dealy)
		acArr:addObject(acDelay)
	end

	-- local EaseExponentialOut = CCEaseExponentialOut:create(moveTo1)
	local moveTo=CCMoveTo:create(time,posTb)
	local EaseExponential = CCEaseExponentialInOut:create(moveTo)
	acArr:addObject(EaseExponential)

	if callFun then
		local callFunc=CCCallFunc:create(callFun)
		acArr:addObject(callFunc)
	end
	local seq=CCSequence:create(acArr)
	sp:runAction(seq)
end

function XE_scaleTo(sp, scale, time, callFun, dealy)
	local time=time or 0.1
	local acArr=CCArray:create()

	if dealy then
		local acDelay = CCDelayTime:create(dealy)
		acArr:addObject(acDelay)
	end

    local scaleTo = CCScaleTo:create(time, scale, scale)
	acArr:addObject(scaleTo)

	if callFun then
		local callFunc=CCCallFunc:create(callFun)
		acArr:addObject(callFunc)
	end
	local seq=CCSequence:create(acArr)
	sp:runAction(seq)
end

function XE_dealyFun(sp, dealy, callFun)
	local time=time or 0.1
	local acArr=CCArray:create()
	local acDelay = CCDelayTime:create(dealy)
	acArr:addObject(acDelay)
	
	local callFunc=CCCallFunc:create(callFun)
	acArr:addObject(callFunc)

	local seq=CCSequence:create(acArr)
	sp:runAction(seq)
end

function XE_setBlend(sp, src, dst)
	local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=src or GL_ONE
    blendFunc.dst=dst or GL_ONE
    sp:setBlendFunc(blendFunc)
end
