-- 杂货铺 分享弹板
acZhpShareSD=newSmallDialog:new()

function acZhpShareSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZhpShareSD:initOtherParams(params)
    if params.acKey then
        self.acKey = params.acKey
    end
    if params.shopProp then
        self.shopProp = params.shopProp
    end
    if params.price then
        self.price = params.price
    end
    if params.priceDesc then
        self.priceDesc = params.priceDesc
    end
    if params.shareDesc then
        self.shareDesc = params.shareDesc
    end
    if params.shareMsg then
        self.shareMsg = params.shareMsg
    end
    if params.shareCode then
        self.shareCode = params.shareCode
    end
    if params.wt then
        self.wt = params.wt
    end
end

function acZhpShareSD:initContent()
    local appear, sellPropInfo, price, shareCode
    local numDescStr, sellDescStr
    if self.acKey == "zhp" then
        appear = acZhpVoApi:getAppear()
        sellPropInfo = acZhpVoApi:getSellPropInfo()
        price = acZhpVoApi:getSelfPrice()
        shareCode = acZhpVoApi:getSelfCode()
        numDescStr = getlocal("ac_zhpV"..appear.."_lb_priceDesc")
        sellDescStr = getlocal("ac_zhpV"..appear.."_lb_shareDesc")
    else
        sellPropInfo = self.shopProp
        price = self.price
        shareCode = self.shareCode
        numDescStr = self.priceDesc
        sellDescStr = self.shareDesc
    end
    -- 图标
    local iconSize = 100
    local sellIcon,scale=G_getItemIcon(sellPropInfo, iconSize, true, self.layerNum)
    sellIcon:setAnchorPoint(ccp(0.5, 1))
    sellIcon:setPosition(ccp(self.dialogWidth/2, self.dialogHeight - 80))
    sellIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(sellIcon,1)

    -- 价格    
    local nodew = 0
    local descNode=CCNode:create()
    descNode:setAnchorPoint(ccp(0.5, 0.5))
    descNode:setPosition(ccp(sellIcon:getPositionX(), sellIcon:getPositionY() - 125))
    self.bgLayer:addChild(descNode, 1)

    local numDescLb = G_addLb(descNode, ccp(nodew, 0), numDescStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    nodew = nodew + G_getW(numDescLb) + 5
    local priceLb = G_addLb(descNode, ccp(nodew, 0), FormatNumber(price), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
    nodew = nodew + G_getW(priceLb)

    descNode:setContentSize(CCSizeMake(nodew,1))

    -- 描述
    local descBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 90), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.dialogWidth-20, 105), {anchorCcp=ccp(0.5, 0), childNum=1})
    local descLb = G_addWrapLb(descBg, getCenterPoint(descBg), sellDescStr, G_getLS(20,16), G_getW(descBg)-60, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 分享码
    local numBg = G_addScale9Sp(self.bgLayer,ccp(self.dialogWidth/2, 200),"newUI_bkg14.png",CCRect(0,0,0,0),CCSizeMake(320, 50),{anchorCcp=ccp(0.5, 0), childNum=1})
    G_addLb(numBg, getCenterPoint(numBg), shareCode, 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    
    -- 两个按钮
    self:addShareBtn()
end

function acZhpShareSD:addShareBtn()
    local appear, itemPrice, shareCode
    local chatContent
    if self.acKey == "zhp" then
        appear = acZhpVoApi:getAppear()
        itemPrice = acZhpVoApi:getSelfPrice()
        shareCode = acZhpVoApi:getSelfCode()
        chatContent = getlocal("ac_zhpV"..appear.."_lb_shareMsg", {itemPrice})
    else
        itemPrice = self.price
        shareCode = self.shareCode
        chatContent = self.shareMsg
    end

    local sendBtnPosY = 30
    local fontSize = G_getLS(20, 16)
    local function sendReportHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        base.lastSendTime=base.serverTime
        local channelType=tag or 1
        
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()

        if allianceVoApi:isHasAlliance() == false and channelType ~= 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_allianceshare_lab5"),28)
            do return end
        end

        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
        local codeEtWeeTs
        if self.acKey == "zhp" then
            codeEtWeeTs = acZhpVoApi:getWT()
        else
            codeEtWeeTs = self.wt
        end
        params["zhpShareData"] = {itemPrice = itemPrice, shareCode = shareCode, uid = sender, codeWT=codeEtWeeTs, acKey=self.acKey}
        local aid=playerVoApi:getPlayerAid()
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        elseif aid then
            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        
    end
    local worldItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sendReportHandler,1,getlocal("alliance_send_channel_1"),fontSize)
    worldItem:setAnchorPoint(ccp(0.5, 0))
    local worldMenu=CCMenu:createWithItem(worldItem);
    worldMenu:setPosition(ccp(self.dialogWidth/2 - 125, sendBtnPosY))
    worldMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(worldMenu)

    local allianceItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sendReportHandler,3,getlocal("alliance_send_channel_2"),fontSize)
    allianceItem:setAnchorPoint(ccp(0.5, 0))
    local allianceMenu=CCMenu:createWithItem(allianceItem);
    allianceMenu:setPosition(ccp(self.dialogWidth/2 + 125, sendBtnPosY))
    allianceMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(allianceMenu)
end

function acZhpShareSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end