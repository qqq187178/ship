-- 极品融合器 珍品道具信息小面板
bestMixerPropInfoSD = smallDialog:new()
function bestMixerPropInfoSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 520
    nc.dialogHeight = 500

    return nc
end

function bestMixerPropInfoSD:init(params)
    
    self.layerNum = params.layerNum
    local closeCallBack = params.callBack
    self.propIdx = params.pIdx

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("playerInfo"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local status,leftTime = bestMixerVoApi:getShopStatusAndLeftTime(self.propIdx)
    self.propList = bestMixerVoApi:getItemList()
    local cellData = self.propList[self.propIdx]
    local propData = bestMixerVoApi:getItemData(cellData[1])
    local propConfig = bestMixerCfg.itemList[cellData[1]]
    local propData1 = FormatItem(propData)
    propData = propData1[1]

    local iconHeight = 100
    local isNoBg = nil
    if propData.type == "badge" then
        isNoBg = 1
    end
    local iconSp = G_getItemIcon(propData,iconHeight,nil,nil,nil,nil,nil,nil,nil,nil,iconHeight+20,nil,nil,nil,isNoBg)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(20,bgHeight-30)
    contentBg:addChild(iconSp)

    local nameLb = GetTTFLabelWrap(propData.name,G_getLS(G_t5, 16),CCSizeMake(bgWidth-230,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(iconSp:getPositionX()+iconHeight+30, iconSp:getPositionY())
    contentBg:addChild(nameLb)

    local descLb = GetTTFLabelWrap(getlocal(propData.desc),G_getLS(G_t5, 16),CCSizeMake(bgWidth-230,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(nameLb:getPositionX(), iconSp:getPositionY()-iconHeight)
    contentBg:addChild(descLb)

    local diffHeight = 30

    local priceLb = GetTTFLabelWrap(getlocal("bestMixer_price",{propConfig.contriCost,propConfig.gemCost}),G_t5,CCSizeMake(bgWidth-50,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    priceLb:setAnchorPoint(ccp(0,1))
    priceLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY()-iconHeight-diffHeight)
    contentBg:addChild(priceLb)
    if bestMixerVoApi:getMyDonate()<propConfig.contriCost or playerVoApi:getGems()<propConfig.gemCost then
        priceLb:setColor(G_ColorRed)
    end

    local statusStr = getlocal("bestMixer_shop_status"..status).."："..GetTimeStrForFleetSlot(leftTime)
    self.statusLb = GetTTFLabelWrap(statusStr,G_t12,CCSizeMake(bgWidth-50,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    self.statusLb:setAnchorPoint(ccp(0,1))
    self.statusLb:setPosition(iconSp:getPositionX(), priceLb:getPositionY()-priceLb:getContentSize().height-diffHeight)
    contentBg:addChild(self.statusLb)

    local buyerStr = getlocal("alliance_info_content")
    if status==1 then
        buyerStr = allianceMemberVoApi:getMemberNameByUid(cellData[3] or 0)
    end
    local buyerLb = GetTTFLabelWrap(getlocal("bestMixer_shop_design",{buyerStr}),G_t15,CCSizeMake(bgWidth-50,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    buyerLb:setAnchorPoint(ccp(0,1))
    buyerLb:setPosition(iconSp:getPositionX(), self.statusLb:getPositionY()-self.statusLb:getContentSize().height-diffHeight)
    contentBg:addChild(buyerLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)

    local function infoHandler()
        PlayEffect(audioCfg.mouseClick)
        local tmpData = FormatItem(propConfig.item)
        tmpData = tmpData[1]
        bestMixerVoApi:showPropDetailDialog(self.layerNum+1,propConfig.type,tmpData.key,tmpData)
    end
    local tipItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", infoHandler)
    tipItem:setAnchorPoint(ccp(1,0.5))
    tipItem:setPosition(self.dialogWidth-20,contentBg:getPositionY()+contentBg:getContentSize().height-35-iconHeight/2)

    -- 分配
    local function selectHandler()
        PlayEffect(audioCfg.mouseClick)
        local statusTmp = bestMixerVoApi:getShopStatusAndLeftTime(self.propIdx)
        if statusTmp==0 and allianceMemberVoApi:checkMemberRoleByUid(playerVoApi:getUid())==true then
            local function selectCallBack(uid)
                if uid then
                    local function allotCallBack()
                        self:close()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        if closeCallBack then
                            closeCallBack()
                        end
                    end
                    bestMixerVoApi:requestItemAllot(allotCallBack,self.propIdx,cellData[1],tonumber(uid))
                end
            end
            bestMixerVoApi:showSelectUserDialog(self.layerNum+1,selectCallBack)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_allot_prompt"),28)
        end
    end
    self.selectItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", selectHandler, 2, getlocal("bestMixer_allot"), 26)
    self.selectItem:setAnchorPoint(ccp(0.5, 0.5))
    self.selectItem:setPosition(-99999, 50)
    self.selectItem:setScale(0.8)
    self.selectItem:setEnabled(false)
    
    -- 购买
    local function buyHandler()
        PlayEffect(audioCfg.mouseClick)
        local statusTmp = bestMixerVoApi:getShopStatusAndLeftTime(self.propIdx)
        if statusTmp==0 then 
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_shop_buy_prompt2"),28)
            do return end
        elseif statusTmp==1 and cellData[3]~=playerVoApi:getUid() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_shop_buy_prompt3"),28)
            do return end
        end
        if bestMixerVoApi:getMyDonate()<propConfig.contriCost then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_shop_buy_prompt4"),28)
            do return end
        end
        if playerVoApi:getGems()<propConfig.gemCost then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage7005"),28)
            do return end
        end
        local function okHandler()
            local function buyCallBack(showReward)
                if showReward==true then
                    for k,v in pairs(propData1) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                    end
                    G_showRewardTip(propData1)
                end
                if closeCallBack then
                    closeCallBack()
                end
                self:close()
            end
            bestMixerVoApi:requestItemBuy(buyCallBack,self.propIdx,cellData[1],SizeOfTable(self.propList))
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("bestMixer_buy_prompt",{propConfig.contriCost,propConfig.gemCost}),nil,self.layerNum+1)
    end
    self.buyItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", buyHandler, 2, getlocal("buy"), 26)
    self.buyItem:setAnchorPoint(ccp(0.5, 0.5))
    self.buyItem:setPosition(self.dialogWidth/2, 50)
    self.buyItem:setScale(0.8)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(self.selectItem)
    closeBtn:addChild(self.buyItem)
    closeBtn:addChild(tipItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    if status==0 then
        self.selectItem:setPositionX(self.dialogWidth/2)
        if allianceMemberVoApi:checkMemberRoleByUid(playerVoApi:getUid())==true then
            self.selectItem:setEnabled(true)
        end

        self.buyItem:setPositionX(-99999)
        self.buyItem:setEnabled(false)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()

    base:addNeedRefresh(self)
end

function bestMixerPropInfoSD:tick()
    local status,leftTime = bestMixerVoApi:getShopStatusAndLeftTime(self.propIdx)
    if self.statusLb then
        local statusStr = getlocal("bestMixer_shop_status"..status).."："..GetTimeStrForFleetSlot(leftTime)
        self.statusLb:setString(statusStr)
    end
    if status==0 then
        self.selectItem:setPositionX(self.dialogWidth/2)
        if allianceMemberVoApi:checkMemberRoleByUid(playerVoApi:getUid())==true then
            self.selectItem:setEnabled(true)
        else
            self.selectItem:setEnabled(false)
        end

        self.buyItem:setPositionX(-99999)
        self.buyItem:setEnabled(false)
    else
        self.buyItem:setPositionX(self.dialogWidth/2)
        if status==2 then
            self.buyItem:setEnabled(true)
        elseif status==1 then
            local cellData = self.propList[self.propIdx]
            if cellData[3]==playerVoApi:getUid() then
                self.buyItem:setEnabled(true)
            else
                self.buyItem:setEnabled(false)
            end
        end

        self.selectItem:setPositionX(-99999)
        self.selectItem:setVisible(false)
    end
end

function bestMixerPropInfoSD:dispose()
    base:removeFromNeedRefresh(self)

    self.dialogWidth = nil
    self.dialogHeight = nil

    self = nil
end
