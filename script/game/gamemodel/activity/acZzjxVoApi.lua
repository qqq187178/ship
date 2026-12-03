acZzjxVoApi={
	
}

function acZzjxVoApi:getAcVo()
	return activityVoApi:getActivityVo("zzjx")
end

function acZzjxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZzjxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZzjxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZzjxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZzjxVoApi:canReward()
	return false
end

function acZzjxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZzjxVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 价格的字符串
function acZzjxVoApi:getBtnPrice(idx)
	local moneyNum=G_getMoney_ac(idx)
	if idx == 0 then
		moneyNum = "0"
	end
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    return mType.." "..moneyNum
end

-- 判断某个档位的是否有可领取的奖励
function acZzjxVoApi:checkCanGetAward(index)
	local canGet = false
	local vo = self:getAcVo()
	if vo.charge and vo.charge[index] then
		for i = 1, #vo.charge[index] do
			local singleData = vo.charge[index][i]
			local singleCfg = vo.acCfg.chargeList[index][i]

			local curBuyNum = vo.charge[index][i][1] -- 已经购买的次数
			local curGetNum = vo.charge[index][i][2] -- 奖励已经领取的次数
			local buyLimit = singleCfg.limit-- 购买次数上限

			if curBuyNum > 0 and curGetNum < curBuyNum then
				canGet = true
			end
		end	
	end
	return canGet
end

-- 本地服模拟直购
function acZzjxVoApi:zgTest(product_name, callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zzjx then
			self:updateData(sData.data.zzjx)
			if callBack then
				callBack(type, sData.data.zzjx)
			end
		end
	end
	socketHelper:zzjx_zgTest(product_name, requestCallBack)
end

--展示军团宝箱的内容
function acZzjxVoApi:showallianceBox(layerNum,gid)
	require "luascript/script/config/gameconfig/allianceGiftCfg"
	local vo = self:getAcVo()
	if vo.allianceBoxLv and vo.allianceBoxLv > 0 then
		local btnTb={{name=getlocal("confirm"),callback=function()end}}
		local sbReward
		for k, v in pairs(allianceGiftCfg.giftRewardList[gid]) do
			if v.lv == vo.allianceBoxLv then
				sbReward = FormatItem(allianceGiftCfg[v.rPool],nil,true)
			end
		end
		local titleStr=getlocal("alliance_gift_name_"..allianceGiftCfg.giftList[gid].quality)
		local desStr=getlocal("ac_mrthlb_lb8",{titleStr})
		bagVoApi:showPropDisplaySmallDialog(layerNum+1,sbReward,titleStr,desStr,btnTb)
	else
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb7"),nil,200)
	end
end

-- 至臻精选主界面
function acZzjxVoApi:showDialog(layerNum, refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle="activity_zzjx_title"
	local openDialog=acZzjxDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum + 1)
end
