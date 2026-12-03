crazytankTriggerGift=newSmallDialog:new()

function crazytankTriggerGift:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end
function crazytankTriggerGift:disposeOther( )
	base:removeFromNeedRefresh(self)
    crazytankVoApi:removeShowedDialog(self)
	G_rp("public/crazytank/crazyActive_CFLB", 1)
    -- G_rp("public/crazytank/crazytank_boss")
	self.curClickSp = nil
end
function crazytankTriggerGift:initContent()
	-- G_ap("public/crazytank/crazyActive_CFLB",1)
    -- G_ap("public/crazytank/crazytank_boss")
	base:addNeedRefresh(self)
	crazytankVoApi:addShowedDialog(self)

	self.giftId		 = self.dataTb[1]
	self.cfData      = self.dataTb[2]
	self.cfAwardData = self.dataTb[3]

	local isHasFree = false

	if not self.cfData[4] or ( next(self.cfData[4]) and self.cfData[4][1] and tonumber(self.cfData[4][1]) and tonumber(self.cfData[4][1]) == 0 ) then
		isHasFree = true
	end
	self.isHasFree = isHasFree

    self.bgLayer:setOpacity(0)
    self.titleBg:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    self.bgWidth = bgWidth
    self.bgHeight = bgHeight

    G_addScale9Sp2(self.bgLayer, ccp(bgWidth * 0.5, bgHeight * 0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 255*0.5,zorder=0})

    local bgSprie = G_addSp3(self.bgLayer,ccp(bgWidth * 0.5, bgHeight * 0.5 + 100),"crazyActive_CFLB_bg.png",{anchorCcp=ccp(0.5,0.5), priority = -(self.layerNum - 1) * 20 - 3, zorder = 1,})

    G_addLb(bgSprie,ccp(40,328),getlocal("crazytank_TriggerGiftTitle"),G_getLS(34,25),{anchorCcp=ccp(0,0.5),bold=true,fColor=G_ColorYellow})

    local timeOverLb = G_addLb(bgSprie,ccp(40,298),"",G_getLS(22,18),{anchorCcp=ccp(0,0.5),bold=true})
    self.timeOverLb = timeOverLb

    self.chosePosTb = {ccp(bgWidth * 0.5 - 65,bgHeight * 0.5 - 200),ccp(bgWidth * 0.5 +  65,bgHeight * 0.5 - 200)}
    local function choseFunc(_,_,tag)
    	if self.curClickSp then
    		self.curClickSp:setPosition(self.chosePosTb[tag])
    	end
    	self:refreshAwardAndClickSp(tag)
    end
    for i=1,2 do
    	
    	G_addSp3(self.bgLayer,self.chosePosTb[i],"crazyActive_CFLB_grayBg.png",{anchorCcp=ccp(0.5,0.5),priority = -(self.layerNum - 1) * 20 - 4, tag=i,clickWait = true, callFun =choseFunc})

    	if i == 1 then
    		local curClickSp = G_addSp3(self.bgLayer,self.chosePosTb[i],"crazyActive_CFLB_YellowBg.png",{anchorCcp=ccp(0.5,0.5),zorder = 1})
    		self.curClickSp = curClickSp
    	end

    	local btnStr1 = getlocal("ac_flzk_btn_free")
    	if i == 2 then
            local isMoneyPurchase = G_isMoneyPurchase(chargeId)
            if isMoneyPurchase then
        		local mnyData = self.cfAwardData[2]
    		    btnStr1 = G_getRechargeMoney(mnyData.rmb, G_isGermony() and mnyData.depid or mnyData.pid)
            else
                btnStr1 = getlocal("buy")
            end
		end

		G_addLb(self.bgLayer,self.chosePosTb[i],btnStr1,G_getLS(20,18),{anchorCcp=ccp(0.5,0.5),zorder = 2})
    end
    local showTag = isHasFree and 1 or 2
    -- print("self.cfData------>>>",self.cfData[4],isHasFree, showTag)
    choseFunc(nil,nil,showTag)

    self:tick()

    G_addSp3(bgSprie,ccp(570,330),"crazytank_closeBtn2.png",{anchorCcp=ccp(0.5,0.5),priority = -(self.layerNum - 1) * 20 - 99,clickWait = true, callFun =function( )
    	self:close()
    end})
end

function crazytankTriggerGift:refreshAwardAndClickSp(tag )
	if self.showSp then
		self.buyBtn = nil
		self.buyBtnLb = nil
		self.showSp:removeFromParentAndCleanup(true)
		self.showSp = nil
	end
    local isMoneyPurchase = nil
    local cost = nil
	local showSp = G_addScale9Sp2(self.bgLayer, ccp(self.bgWidth * 0.5, self.bgHeight * 0.5  - 70), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 180), {anchorCcp = ccp(0.5,0.5), opacity = 0,zorder=100})
	self.showSp = showSp

	local btnStr1 = G_isCrazyna() and getlocal("daily_lotto_tip_2") or getlocal("crystalYield2")
	local mnyData = self.cfAwardData[2]
    local revGem = mnyData.triggerRevGem
	if tag == 2 then
        local chargeId = mnyData.pid
        isMoneyPurchase = G_isMoneyPurchase(chargeId)
        if isMoneyPurchase then
    	    btnStr1 = G_getRechargeMoney(mnyData.rmb, G_isGermony() and mnyData.depid or mnyData.pid)
        else
            cost = mnyData.gems or 9999999
            btnStr1 = getlocal("warTale_lb7", {cost})
            chargeId = mnyData.id
        end
	    self.buyBtnLb = btnStr1
	end
    local zgpid = G_isGermony() and mnyData.depid or mnyData.pid
    crazytankVoApi:setCurTriggerGiftZgPid(zgpid)
	local function clickFunc()
		if tag == 1 then
			local function getFreeAwardOver()
				self.isHasFree = false
				self:refreshAwardAndClickSp(1)
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
			end
            ---- id 默认写 1 为免费！！！！！如果配置变成多个免费，改动就不能光这里！！！！！
			crazytankVoApi:triggerGiftFreeSocket(getFreeAwardOver,1)--self.giftId)
		else
			if isMoneyPurchase then
    			if G_isMoneyPurchase(zgpid) then 
    	            self:setPurchaseCooling(zgpid)
    	            --去充值
    	            G_rechargeHandler(zgpid, mnyData.rmb, nil, self.layerNum)
    	            self:close()
                end
            else
                --金币不足弹充值金币
                local gems = playerVoApi:getGems()
                if cost > gems then
                    GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
                else
                    local descTb = {getlocal("jxcard_res_operateTip3", {cost}), {nil, G_ColorYellowPro2, nil}}
                    local cmd = "active."------------!!!!!!!!!!!!!!!!

                    G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()
                        crazytankVoApi:sockRequest(cmd, {id = chargeId,}, function()
                            playerVoApi:setGems(playerVoApi:getGems() - cost)
                            local tipStr = getlocal("vip_tequanlibao_goumai_success")
                            --飘字
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                    tipStr, 28)

                            crazytankVoApi:sockRequest("get", {}, function ()
                                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox.equip"})
                                self:close()
                            end)
                        end)   
                    end)
                end
            end
		end
	end
	local awardBtn,awardMenu = G_createBotton(showSp,ccp(G_SW * 0.5, 50),{btnStr1,G_getLS(18,14),G_ColorBlack},"crazytank_newBtn2.png","crazytank_newBtn2.png","crazytank_newBtn2.png",clickFunc,0.6,-(self.layerNum-1)*20-4,nil,nil,nil,nil,nil,nil,nil,nil,{lbtag=74751})
	self.buyBtn = awardBtn
	if tag == 1 and not self.isHasFree then
		awardBtn:setEnabled(false)
	end


	local rewardData = self.cfAwardData[tag].r
	local rewardFmtTb = FormatItem2(rewardData,false,false)
	local rwdNum = SizeOfTable(rewardFmtTb)
	local subSize = 0
	local stMovSize = 80
	local usePosX = G_SW * 0.5
	if rwdNum == 2 then
		subSize = 40
	elseif rwdNum == 3 then
		subSize = 80
	elseif rwdNum == 4 then
		subSize = 80 + 40
	elseif rwdNum == 5 then
		subSize = 80 * 2
	end
	local stPosx = usePosX - subSize

	local isize = 65
	for index,value in ipairs(rewardFmtTb) do
		local icon,iconScale
        local icon = G_getItemIcon2(value, isize, true, self.layerNum, function ( ... )
            if value.type == "ce" then
                local eqlsit1 = crazytankVoApi:getCfg().eqlsit1
                local eAttributes = G_clone(eqlsit1[value.key])
                local lv = eAttributes.lv
                local ra =  eAttributes.ra
                      eAttributes.lv = nil
                      eAttributes.ra = nil
                local equip = crazytankVoApi:formatAEquip(value.key, lv, ra, eAttributes)

                local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true)
            else
                return true-- G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
            end
        end, {isNumShow = false, priority = -(self.layerNum - 1) * 20 - 4})
        icon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(stPosx + (index - 1) * stMovSize, 138)
        local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition( G_getW(icon) - 6, 6)
        showSp:addChild(icon)

        if value.type == "ce" then
            local level = crazytankVoApi:getCfg().eqlsit1[value.key].lv
            numLb:setString(getlocal("fightLevel", {level}))
        end

        icon:addChild(numLb,4)

        local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        numBg:setAnchorPoint(ccp(1,0))
        numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        numBg:setPosition(ccp(icon:getContentSize().width-5,5))
        numBg:setOpacity(150)
        icon:addChild(numBg,3)

        -- if flickTb[index] == 1 then
        --     local pW = G_getW(icon, true)
        --      G_addRectFlicker2(icon, pW / 100 + 0.2, pW / 100 + 0.2, index, "y", nil, 10)
        -- end
	end

    if tag == 2 and revGem and tonumber(revGem) then
        local revSp = G_addSp3(showSp,ccp(G_SW * 0.75,175),"crazyActive_JF_saleBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(revSp,ccp(42.5,50),getlocal("activity_customRechargeRebate_rebate").."\n"..revGem * 100 .. "%",G_getLS(20,18),{anchorCcp=ccp(0.5,0.5)})
    end
end

function crazytankTriggerGift:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("cflbbbb", rechargeId, 120)
    self:checkPurchaseCooling(rechargeId)
end

function crazytankTriggerGift:WillOverTime( )
	if self.timeOverLb and self.cfData and self.cfData[1] then
		local leftTime = self.cfData[1] + 1800 - base.serverTime
	    timeStr = getlocal("activity_zdycz_cd2") ..  G_formatActiveDate(leftTime)
	    self.timeOverLb:setString(timeStr)
	end
end

function crazytankTriggerGift:tick() 
    if crazyTankGuideMgr and crazyTankGuideMgr.showFlag then
        self:close()
        do return end
    end
	if self.buyBtnLb and self.cfAwardData and self.cfAwardData[2] then
		local mnyData = self.cfAwardData[2]
		local zgpid = G_isGermony() and mnyData.depid or mnyData.pid
	    self:checkPurchaseCooling(zgpid)
	end

	self:WillOverTime()
end

function crazytankTriggerGift:checkPurchaseCooling(rechargeId)
	if not self.buyBtnLb then
		do return end
	end
    local buyBtn = self.buyBtn
    if not buyBtn or not tolua.cast(buyBtn, "CCMenuItemSprite") then
        return
    end
    buyBtn = tolua.cast(buyBtn, "CCMenuItemSprite")
    local btnLb = tolua.cast(buyBtn:getChildByTag(74751), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("cflbbbb", rechargeId)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            buyBtn:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.buyBtnLb)
            buyBtn:setEnabled(true)
        end
    end
end