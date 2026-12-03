acDragonBFVoApi = {
}

function acDragonBFVoApi:getAcVo()
	return activityVoApi:getActivityVo("zongzizuozhan")
end

--得到显示的配置
function acDragonBFVoApi:getMaterialShowCfg()
	local acVo = self:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		return acVo.show
	end
	return nil
end

--得到制作道具的配置
function acDragonBFVoApi:getMakePropCfg()
	local acVo = self:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		return acVo.exchange
	end
	return nil
end

-- mType a 充值  b 消费  c 攻打矿点  d 攻打关卡
function acDragonBFVoApi:getMaterialCfgById(mType)
	local acVo = self:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		if acVo.getMaterial and acVo.getMaterial[mType] then
			return acVo.getMaterial[mType]
		end
	end
	return nil
end

function acDragonBFVoApi:getMakePropCfgByIndex(index)
	local pCfg = self:getMakePropCfg()
	if pCfg then
		return pCfg[index]
	end
	return nil
end
--得到玩家拥有的某种材料的数量 mName = z1/z2/z3/z4
function acDragonBFVoApi:getMaterialNumByName(mName)
	local acVo = self:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		if acVo.mData and acVo.mData[mName] then
			return tonumber(acVo.mData[mName])
		end
	end
	return 0
end

--得到玩家充值或消费数量
function acDragonBFVoApi:getUserDoNum(mType)
	local acVo = self:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		if mType == "a" and acVo.buy then--充值
			return acVo.buy
		elseif mType == "b" and acVo.cost then--消费
			return acVo.cost
		end
	end
	return 0
end

-- 是否有可以领取的奖励
function acDragonBFVoApi:canReward()
	local pCfg = self:getMakePropCfg()
	if pCfg then
		for k,v in pairs(pCfg) do
			if v and v.n then
				local makeFlag = true
				for k1,v1 in pairs(v.n) do
					local had = self:getMaterialNumByName(v1[1])
					local need = tonumber(v1[2])
					if had < need then
						makeFlag = false
						break
					end
				end

				if makeFlag == true then
					return true
				end

			end
		end
	end
	return false
end

function acDragonBFVoApi:getMaxMakeNumByIndex(index)
	local pCfg = self:getMakePropCfgByIndex(index)
	if pCfg then
		local max
		for k,v in pairs(pCfg.n) do
			local had = self:getMaterialNumByName(v[1])
			local need = tonumber(v[2])
			if had < need then
				return 0
			else
				if max == nil then
					max = math.floor(had/need)
				else
					max = math.min(max,math.floor(had/need))
				end
			end
		end
		if max == nil then
			max = 0
		end
		return max
	end
	return 0
end

--制作粽子道具 id 1甜粽子 2咸粽子
function acDragonBFVoApi:makeProp(index,selectedNum,updateCallBack)
	local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = self:getAcVo()
            if acVo ~= nil and activityVoApi:isStart(acVo) == true then
            	
            	if sData.data then
            		if sData.data.zongzizuozhan then
            			local pCfg = self:getMakePropCfgByIndex(index)
            			local id = tonumber(RemoveFirstChar(pCfg.reward))
            			bagVoApi:addBag(id,selectedNum)
            			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_dragonBF_makeSuccess",{selectedNum,getlocal(propCfg[pCfg.reward].name)}),30)
	            		acVo:updateSpecialData(sData.data.zongzizuozhan)
	            		activityVoApi:updateShowState(acVo)
						acVo.stateChanged = true -- 强制更新数据
						if updateCallBack then
							updateCallBack()
						end
					end
            	end
            end
        end
    end

	socketHelper:dragonBFPropMake(index,selectedNum,onRequestEnd)
end

--充值后
function acDragonBFVoApi:afterRecharge(addMoney)
	local addMoney = tonumber(addMoney) or 0
	if addMoney > 0 then
        local acVo = self:getAcVo()
	    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
			if acVo.buy then--充值
				acVo.buy = acVo.buy + addMoney
			else
				acVo.buy = addMoney
			end
			local mCfg = self:getMaterialCfgById("a")--"a"充值得材料
			local getMnum = math.floor(acVo.buy / tonumber(mCfg.num))--得到多少组配置的相关材料
			local lastBuy = acVo.buy % tonumber(mCfg.num)--剩余的充值金额
            if acVo.mData == nil then
            	acVo.mData = {}
            end
            acVo.mData[mCfg.get[1]] = (acVo.mData[mCfg.get[1]] or 0) + getMnum * tonumber(mCfg.get[2])
			acVo.buy = lastBuy

			activityVoApi:updateShowState(acVo)
			acVo.stateChanged = true -- 强制更新数据
		end
	end
end



