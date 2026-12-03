-- 首充翻倍 界面在充值钻石
acScfbVoApi={
	
}

function acScfbVoApi:getAcVo()
	return activityVoApi:getActivityVo("firstChargeDouble")
end

function acScfbVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateSpecialData(data)
	activityVoApi:updateShowState(vo)
end

function acScfbVoApi:canReward()
	return false
end

function acScfbVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acScfbVoApi:addGcmIcon(node , baseNum, lbSize)
	local addGemBg = CCSprite:createWithSpriteFrameName("first_chargeBg.png")
	addGemBg:setAnchorPoint(ccp(1,0.5))
	addGemBg:setPosition(ccp(node:getContentSize().width - 7, 140))
	node:addChild(addGemBg)

	require "luascript/script/config/gameconfig/firstChargeDoubleCfg"
	local cfg = firstChargeDoubleCfg.cfg1
	local addnum = cfg.rate + 1


	local firstStr = GetTTFLabel(getlocal("firstRechargeLabel"),lbSize)
	firstStr:setAnchorPoint(ccp(0.5,1))
	firstStr:setPosition(ccp(addGemBg:getContentSize().width / 2,addGemBg:getContentSize().height/2 + 40))
	addGemBg:addChild(firstStr,1)
	firstStr:setDimensions(CCSizeMake(85, 0))
	firstStr:setColor(ccc3(252, 244, 189))

	local addnumSpr = rechargeTabNew:setNumPicture(true, addnum, "recharge_1_", 24)
	addnumSpr:setScale(0.9)
	addnumSpr:setAnchorPoint(ccp(0.5,0.5))
	local nodeWidth = string.len(addnum) * 28 / 2
	addnumSpr:setPosition(ccp(addGemBg:getContentSize().width/2 - nodeWidth + 5, addnumSpr:getContentSize().height /2 + 35))
	addGemBg:addChild(addnumSpr,1)
end

function acScfbVoApi:refreshFirstchar(callBack)
	local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.firstChargeDouble then
            self:updateData(sData.data.firstChargeDouble)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:scfb_refresh(requestCallBack)
end


