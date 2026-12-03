acVipShop2VoApi={
}

function acVipShop2VoApi:getAcVo()
	return dailyActivityVoApi:getActivityVo("vipshop2")
end

function acVipShop2VoApi:updataData(data)
	local vo=self:getAcVo()
	if vo then
		vo:updateData(data)
	end
end

--商店vip类别数量
function acVipShop2VoApi:getShopListLen()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.shopList then
		return SizeOfTable(vo.acCfg.shopList)
	end
	return 0
end

--商店配置
function acVipShop2VoApi:getShopListCfgIndex(index,subIndex)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.shopList and vo.acCfg.shopList[index] and vo.acCfg.shopList[index][subIndex] then
		return vo.acCfg.shopList[index][subIndex]
	end
	return nil
end

--某类vip商店数量
function acVipShop2VoApi:getShopListLenByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.shopList and vo.acCfg.shopList[index] then
		return SizeOfTable(vo.acCfg.shopList[index])
	end
	return 0
end

--某类最小vip
function acVipShop2VoApi:getMinVipByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.vipGroup and vo.acCfg.vipGroup[index] then
		return vo.acCfg.vipGroup[index]
	end
	return 9999
end


function acVipShop2VoApi:getBuyNumByIndex(index,subIndex)
	local vo=self:getAcVo()
	if vo and vo.buyTb and vo.buyTb[index] and vo.buyTb[index][subIndex] then
		return vo.buyTb[index][subIndex]
	end
	return 0
end

function acVipShop2VoApi:getNextResetTime()
	local vo=self:getAcVo()
	if vo and vo.reset then
		return vo.reset + 86400 * 7
	end
	return 0
end

function acVipShop2VoApi:canReward()
	return false
end

function acVipShop2VoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.vipshop2 then
		        self:updataData(sData.data.vipshop2)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:vipShop2_refresh(getSuccess)
end

function acVipShop2VoApi:buy(index,subIndex,buyNum,callback)
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.shopList[index] then
		if vo.reset and base.serverTime > vo.reset + 86400 * 7 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9000"),30)
			do return end
		end
		local shopCfg = vo.acCfg.shopList[index][subIndex]
		if shopCfg then
			local costGems = shopCfg.value * buyNum
			local function buySuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	if sData and sData.data and sData.data.vipshop2 then
				        self:updataData(sData.data.vipshop2)
				        if sData.data.vipshop2.reward then
		                    local reward=FormatItem(sData.data.vipshop2.reward)
		                    for k,v in pairs(reward) do
		                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
		                    end
		                    G_showRewardTip(reward,true)
					    end
					    self:daDian(shopCfg.index,buyNum)
					    if callback ~= nil then
				        	callback()
				        end
				    end
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:vipShop2_buy(index,subIndex,buyNum,buySuccess)
		end
	end
end

function acVipShop2VoApi:daDian(index,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="vipshop2_"..index
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acVipShop2VoApi:showDialog(layerNum)
	local acVo = self:getAcVo()
	if acVo then
		local function show( ... )
			require "luascript/script/game/scene/gamedialog/activityAndNote/acVipShopDialog"
		    local td = acVipShopDialog:new()
		    local tabTb ={}
		    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("vipShop2_title"),true,layerNum + 1)
		    sceneGame:addChild(dialog,layerNum)
		end
		self:getAcData(show)
	end
end