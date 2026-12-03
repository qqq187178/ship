
-- 战舰涂装 激活涂装小面板
boatSkinActiveSD=newSmallDialog:new()

function boatSkinActiveSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.upgradeFlag = false

    return nc
end

function boatSkinActiveSD:initOtherParams(params)
    if params.skinId then
        self.skinId = params.skinId
    end
end

function boatSkinActiveSD:initContent()
    self:refreshContentInner()
end

function boatSkinActiveSD:refreshContentInner()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    -- 使用 G_addSp 创建背景
    self.blackBg = G_addSp(self.bgLayer, ccp(self.conW / 2, self.dialogHeight - 50), "new_boatSkin_jh_content.png", {
        anchorCcp = ccp(0.5, 1),
        childNum = 1
    })

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    -- local topDescBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    -- topDescBg:setAnchorPoint(ccp(0.5,1))
    -- topDescBg:setPosition(bgWidth/2,bgHeight-10)
    -- self.blackBg:addChild(topDescBg)

    local statusStr,status = boatSkinVoApi:getSkinStatuStr(self.skinId,true)
    self.topDescLb = GetTTFLabelWrap(statusStr,G_t5,CCSizeMake(self.blackBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.topDescLb:setAnchorPoint(ccp(0.5,0.5))
    self.topDescLb:setPosition(ccp(bgWidth/2,bgHeight-14))
    self.blackBg:addChild(self.topDescLb,1)
    base:addNeedRefresh(self)

    local skinCfg = boatSkinVoApi:getSkinCfg(self.skinId)
    local skinNum = #skinCfg.itemId
    local posXTb = G_getIconSequencePosx(2,(bgWidth-30)/skinNum,bgWidth/2,skinNum)
    local posY = bgHeight - 50--topDescBg:getPositionY() - topDescBg:getContentSize().height - 20
    local iconHeight = 100
    local itemTb = {p={}}
    for k,v in pairs(skinCfg.itemId) do
        itemTb.p[k] = {}
        itemTb.p[k][""..v] = 1
        itemTb.p[k].index = k
    end
    itemTb = FormatItem(itemTb)

    local selectTag = 1
    local checkSpTb = {}
    local function clickIcon(p1,p2,tag)
        if selectTag~=tag then
            selectTag = tag
            if checkSpTb then
                for k,v in pairs(checkSpTb) do
                    if k==tag then
                        v:setVisible(true)
                    else
                        v:setVisible(false)
                    end
                end
            end
        end
    end
    for k,v in pairs(itemTb) do
        local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(posXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
        iconSp:setScale(iconHeight/iconSp:getContentSize().height)
        self.blackBg:addChild(iconSp,2)

        local dayBgSp = CCSprite:createWithSpriteFrameName("boatSkin_dayBg.png")
        dayBgSp:setAnchorPoint(ccp(0.5,0))
        dayBgSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight)
        self.blackBg:addChild(dayBgSp,3)

        local dayNumLb = GetTTFLabelWrap(boatSkinVoApi:getSkinDayStr(v.key),G_getLS(20,16),CCSizeMake(dayBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        dayNumLb:setAnchorPoint(ccp(0.5,0.5))
        dayNumLb:setPosition(getCenterPoint(dayBgSp))
        dayBgSp:addChild(dayNumLb,1)

        local propNumLb = GetTTFLabelWrap(bagVoApi:getItemNumId(v.id),G_getLS(22,18),CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        propNumLb:setAnchorPoint(ccp(0.5,1))
        propNumLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight - 6)
        self.blackBg:addChild(propNumLb,1)

        -- 复选框背景改为 newUI_select2
        local checkBg = LuaCCSprite:createWithSpriteFrameName("newUI_select2.png",clickIcon)
        checkBg:setAnchorPoint(ccp(0.5,1))
        checkBg:setPosition(propNumLb:getPositionX(),propNumLb:getPositionY()-propNumLb:getContentSize().height-6)
        checkBg:setTag(k)
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        self.blackBg:addChild(checkBg,1)

        -- 复选框选中状态改为 newUI_select1
        local checkSp = CCSprite:createWithSpriteFrameName("newUI_select1.png")
        checkSp:setAnchorPoint(ccp(0.5,0.5))
        checkSp:setPosition(checkBg:getPositionX(),checkBg:getPositionY()-checkBg:getContentSize().height/2)
        if selectTag~=k then
            checkSp:setVisible(false)
        end
        self.blackBg:addChild(checkSp,2)
        checkSpTb[k] = checkSp
    end

    local function funcHandler(tag)
        local propItem = itemTb[selectTag]
        if propItem then
            local hasNum = bagVoApi:getItemNumId(propItem.id)
            if hasNum<=0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage1996"),28)
                do return end
            end
            
            local function confirm()
                local function activeCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        self.upgradeFlag = true
                        local nameStr = getlocal(propCfg[propItem.key].name)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{nameStr}),28)
                        if sData.data.reward then
                            local boatSkinRwd=FormatItem(sData.data.reward,false)
                            for k,v in pairs(boatSkinRwd) do
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                            G_showRewardTip(boatSkinRwd)
                        end
                        self:closeNew()
                    end
                end
                socketHelper:useProc(propItem.id,nil,activeCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatSkin_activeSkinPrompt",{itemTb[selectTag].name}),nil,self.layerNum+1)
        end
    end
    local funcItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",funcHandler,nil,getlocal("tactical_do1"),25)
    funcItem:setAnchorPoint(ccp(0.5,0))
    funcItem:setPosition(self.conW/2,20)
    local btnMenu = CCMenu:createWithItem(funcItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(btnMenu,2)

    local bottomDescLb = GetTTFLabelWrap(getlocal("boatSkin_useSkinDesc"),G_t15,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    bottomDescLb:setPosition(funcItem:getPositionX(),funcItem:getPositionY()+funcItem:getContentSize().height+35)
    self.contentBg:addChild(bottomDescLb,1)
end

function boatSkinActiveSD:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function boatSkinActiveSD:tick()
    if self.topDescLb then
        local statusStr,status = boatSkinVoApi:getSkinStatuStr(self.skinId,true)
        self.topDescLb:setString(statusStr)
    end
end

function boatSkinActiveSD:disposeOther()
    base:removeFromNeedRefresh(self)
end
