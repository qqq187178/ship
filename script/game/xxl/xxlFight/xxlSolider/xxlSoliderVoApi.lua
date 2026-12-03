xxlSoliderVoApi={}

function xxlSoliderVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function xxlSoliderVoApi:addLp(type, isMiss)
	local addLpNum=sxrpgCfg.rageOffer
	-- 未打中回双倍蓝
	if isMiss==true then
		addLpNum=sxrpgCfg.rageOffer2
	end
	local hasNum=0
	local sTb=xxlSoliderMag:ins():getSTb()
	for k,v in pairs(sTb) do
	    if v.vo.colorType==type then
	        hasNum=hasNum+1
	    end
	end
	print("addLp....", addLpNum, hasNum)
	addLpNum=math.ceil(addLpNum/hasNum)
	for k,v in pairs(sTb) do
	    if v.vo.colorType==type then
	    	print("add.....", v.vo.colorType, type)
	        v:addLp(addLpNum)
	    end
	end
end



