acMrthlbVoApi={
	
}

function acMrthlbVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("mrthlb")
end

function acMrthlbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	acFFAcVoApi:updateShowState(vo)
end

function acMrthlbVoApi:refresh(sData)
	if sData.data.version then
		sData.data.mrthlb.version = sData.data.version
	end
	if sData.data.openServerTime then
		sData.data.mrthlb.openServerTime = G_getWeeTs(sData.data.openServerTime)
	end
	if sData.data.allianceBoxLv then
		sData.data.mrthlb.allianceBoxLv = sData.data.allianceBoxLv
	end
    
    self:updateData(sData.data.mrthlb) 
end

function acMrthlbVoApi:showallianceBox(layerNum)
	require "luascript/script/config/gameconfig/allianceGiftCfg"
	local vo = self:getAcVo()
	if vo.allianceBoxLv and vo.allianceBoxLv > 0 then
		local btnTb={{name=getlocal("confirm"),callback=function()end}}
		local sbReward
		for k, v in pairs(allianceGiftCfg.giftRewardList[1]) do
			if v.lv == vo.allianceBoxLv then
				sbReward = FormatItem(allianceGiftCfg[v.rPool],nil,true)
			end
		end
		local titleStr=getlocal("alliance_gift_name_"..allianceGiftCfg.giftList[1].quality)
		local desStr=getlocal("ac_mrthlb_lb8",{titleStr})
		bagVoApi:showPropDisplaySmallDialog(layerNum+1,sbReward,titleStr,desStr,btnTb)
	else
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb7"),nil,200)
	end
end

function acMrthlbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acMrthlbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acMrthlbVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.free == 0 then
		return true
	elseif vo and vo.record and (vo.record[1] == 1 or vo.record[2] == 1 or vo.record[3] == 1) then
		return true
	end
	return false
end

function acMrthlbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 礼包购买记录
function acMrthlbVoApi:getBuyRecord()
	local vo=self:getAcVo()
	local record = {}
	if vo and vo.record then
		record = vo.record
	end
	return record
end

-- 打包购买优化的开关开了没
function acMrthlbVoApi:checkPackageSwitchOpen()
	return G_checkSwitchOpen("mrthlb_package")
end

-- 判断礼包是不是能打包购买
function acMrthlbVoApi:checkCanPackageBuy()
	local canBuy = true
	local buyRecord = self:getBuyRecord()
    for k, v in pairs(buyRecord) do
        if v == 1 or v == 2 then
            canBuy = false
			do break end
        end
    end
	return canBuy
end

-- 批量买过了吗
function acMrthlbVoApi:checkHasPackageBought()
	local vo=self:getAcVo()
	local hasBought = false
	if vo.lb999 == 1 then
		hasBought = true
	end
	return hasBought
end

-- 每日特惠礼包主界面
function acMrthlbVoApi:showDialog(layerNum,parent)
	local acTitle="activity_mrthlb_title"
	local openDialog=acMrthlbDialog:new()
	local vd = openDialog:init(layerNum,parent);
	sceneGame:addChild(vd,layerNum + 1)
end