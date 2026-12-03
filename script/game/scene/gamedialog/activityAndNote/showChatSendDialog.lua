showChatSendDialog = smallDialog:new()

function showChatSendDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function showChatSendDialog:init(layerNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(500, 450)

    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("note"), 22)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local cw=self.bgSize.width - 4
    local ch=self.bgSize.height-100-130
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(cw,ch))
    contentBg:setPosition(ccp(self.bgSize.width / 2, 120))
    self.bgLayer:addChild(contentBg)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("aD_closeDown.png","aD_closeDown.png","aD_closeDown.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1+1)*20-8)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)

    local length=36
    local function changeFun(fn,eB,str)
        local strLen=G_utfstrlen(str, true)
        -- self.tipLb:setString(getlocal("chatNew_lb2",{strLen,length}))
        chatVoApi.publicStr=str
    end

    self.tipLb=G_addWrapLb(self.bgLayer, ccp(5, self.bgSize.height-80), getlocal("chatNew_lb2",{length}), G_getLS(20,16), self.bgSize.width-10, {anchorCcp=ccp(0,0.5)})

    local messageLabel
    -- if G_isIOS() then
    --     messageLabel=GetTTFLabel("",30)
    -- else
        messageLabel=GetTTFLabelWrap(chatVoApi.publicStr,30,CCSizeMake(cw-20,ch-20),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- end
    messageLabel:setAnchorPoint(ccp(0,0))
    messageLabel:setPosition(ccp(10,10))

    local editBox=customEditBoxForShip:new()--这个的文本输入框用最新的（解决android聊天全部删除删不掉的问题）
    local inputMode=CCEditBox.kEditBoxInputModeSingleLine
    local inputFlag=CCEditBox.kEditBoxInputFlagInitialCapsSentence
    local showLength=cw-20
    local editMsgBox,editBoxText=editBox:init(contentBg,messageLabel,"chat_bkg2.png",CCSizeMake(cw-20,ch-20),-(self.layerNum-1)*20-4,length,changeFun,inputFlag,inputMode,true)

    local item={p={{p5969=1,index=1}}}
    local rd=FormatItem(item)[1]
    local hasNum=bagVoApi:getItemNumId(rd.id)
    local costNum=propCfg["p5969"].gemCost
    local function reqFun(isCost, mstr)
        local function realSwitchSubTab(fn, data)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),30)
            if isCost then
                playerVoApi:setGems(playerVoApi:getGems()-costNum)
            else
                bagVoApi:useItemNumId("p5969", 1)
            end
        end

        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime

        local params = playerVoApi:getPlayerDataForChatMsg(channelType,1,mstr)
        params.isPublic=true
        params.callFun = realSwitchSubTab
        socketHelper:sendChatMsg(1,sender,senderName,0,"",params)
    end
    local function sendFun()
        local mstr=messageLabel:getString()
        if G_utfstrlen(mstr, true)<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb7"),30)
            do return end
        elseif G_utfstrlen(mstr, true)>length then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb2",{length}),30)
            do return end
        end
        if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(mstr)==false then
                do return end
            end
        end
        if hasNum>0 then
            reqFun(false, mstr)
        else
            local function callFun()
                reqFun(true, mstr)
            end
            G_checkGem(costNum,getlocal("chatNew_lb3",{costNum}),self.layerNum,callFun)
        end
        self:close()
    end
    local function cancelFun()
        self:close()
    end
    local btnx=self.bgSize.width*0.75
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width*0.25, 10), getlocal("cancel"), "ac_common_btn17.png", "ac_common_btn18.png", cancelFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnx, 10), getlocal("write_email_send"), "ac_common_btn15.png", "ac_common_btn16.png", sendFun, {anchorCcp=ccp(0.5,0), touchNum=5})

    G_addItem(self.bgLayer, self.layerNum, ccp(btnx-2,90), 35, rd, {anchorCcp=ccp(1,0.5), touchNum=5, isHideInfoPanelNum=true})
    G_addLb(self.bgLayer, ccp(btnx+2, 90), hasNum.."/1", 22, {anchorCcp=ccp(0,0.5)})
end
