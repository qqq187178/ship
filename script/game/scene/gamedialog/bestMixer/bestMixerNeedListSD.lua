-- 极品融合器  需求记录面板
bestMixerNeedListSD = smallDialog:new()
function bestMixerNeedListSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 540
    nc.dialogHeight = 720

    return nc
end

function bestMixerNeedListSD:init(params)
    
    self.layerNum = params.layerNum
    local closeCallBack = params.callBack
    local itemKey = params.itemKey

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("resourceRequire"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 20)

    local topBkg=G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})
    local mix=G_getW(topBkg)*0.5
    local my=G_getH(topBkg)

    local propConfig = bestMixerVoApi:getItemCfg(itemKey)
    local propData = FormatItem(propConfig.item)
    propData = propData[1]

    local iconHeight = 100
    local isNoBg = nil
    if propData.type == "badge" then
        isNoBg = 1
    end
    local iconSp = G_getItemIcon(propData,iconHeight,nil,nil,nil,nil,nil,nil,nil,nil,iconHeight,nil,nil,nil,isNoBg)
    iconSp:setAnchorPoint(ccp(0.5,1))
    iconSp:setPosition(mix,my-20)
    topBkg:addChild(iconSp)

    local nameLb = GetTTFLabelWrap(propData.name,G_getLS(20, 28),CCSizeMake(self.dialogWidth-30,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setPosition(mix, my-145)
    nameLb:setColor(G_ColorWhite)
    topBkg:addChild(nameLb)

    local descStr = propData.desc
    if propConfig.type==1 or propConfig.type==3 then
        descStr = getlocal(descStr)
    end
    local descLb = GetTTFLabelWrap(descStr,G_getLS(20, 16),CCSizeMake(self.dialogWidth-100,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setColor(G_ColorWhite)
    descLb:setPosition(mix, my-190)
    topBkg:addChild(descLb)

    local function showTvHandler()

        if self.contentBg then
            self.contentBg:removeFromParentAndCleanup(true)
            self.contentBg = nil
        end

        local needList = {}
        local listTmp = bestMixerVoApi:getItemNeedListByKey(itemKey)
        for k,v in pairs(listTmp) do -- 不在军团列表内的成员需求不显示
            local memberVo = allianceMemberVoApi:getMemberByUid(v.uid)
            if memberVo and SizeOfTable(memberVo)>0 then
                table.insert(needList,v)
            end
        end

        self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(9, 9, 2, 2), function()end)
        self.contentBg:setAnchorPoint(ccp(0.5,0))
        self.contentBg:setContentSize(CCSize(self.dialogWidth - 10,self.dialogHeight-380))
        self.contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
        self.bgLayer:addChild(self.contentBg)

        local bgWidth = self.contentBg:getContentSize().width
        local bgHeight = self.contentBg:getContentSize().height

        local cellWidth = bgWidth
        local cellHeight = 105
        local cellNum = SizeOfTable(needList)
        
        -- 显示所有需求记录
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local needVo = needList[idx+1]
                if needVo then
                    local memberVo = allianceMemberVoApi:getMemberByUid(needVo.uid)

                    if memberVo and memberVo.pId then
                        local photoSp=playerVoApi:getPhotoContainer(memberVo.pId, memberVo.bId, memberVo.aId, memberVo.uid)
                        photoSp:setScale(0.6)
                        photoSp:setAnchorPoint(ccp(0, 0.5))
                        photoSp:setPosition(10,cellHeight*0.5)
                        cell:addChild(photoSp)
                    end

                    -- local iconSp=G_addSp(cell, ccp(10,cellHeight*0.5), "blueBg.png", {anchorCcp=ccp(0,0.5)})
                    -- iconSp:setScale(80/G_getW(iconSp))

                    local nameLb=G_addLb(cell, ccp(120, cellHeight-10), memberVo.name, 20, {anchorCcp=ccp(0,1), fColor=G_ColorWhite})
                    local lvLb=G_addLb(cell, ccp(235, cellHeight-10), G_LV()..memberVo.level, 20, {anchorCcp=ccp(0,1), fColor=G_ColorWhite})
                    local zwLb=G_addLb(cell, ccp(335, cellHeight-10), getlocal("alliance_settings_post")..getlocal("alliance_role"..memberVo.role), 20, {anchorCcp=ccp(0,1), fColor=G_ColorWhite})

                    local timeLb=G_addLb(cell, ccp(cellWidth-5, 5), G_getDateStr(needVo.time,true,false), G_t6, {anchorCcp=ccp(1,0)})

                    local textLb = GetTTFLabelWrap(getlocal("bestMixer_need_word"..needVo.text),G_getLS(20,18),CCSizeMake(cellWidth-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    textLb:setAnchorPoint(ccp(0,0.5))
                    textLb:setPosition(nameLb:getPositionX(), cellHeight*0.5+5)
                    textLb:setColor(G_ColorEquipBlue)
                    cell:addChild(textLb)

                    local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_line4.png",CCRect(9,0,2,2),function()end)
                    lineSp:setContentSize(CCSizeMake(cellWidth-10,lineSp:getContentSize().height))
                    lineSp:setAnchorPoint(ccp(0.5,0.5))
                    lineSp:setPosition(cellWidth/2,0)
                    cell:addChild(lineSp)
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,bgHeight-10),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,5))
        listTv:setMaxDisToBottomOrTop(80)
        self.contentBg:addChild(listTv)

        if cellNum<=0 then
            G_addSp(self.contentBg, ccp(bgWidth/2,bgHeight/2), "newUI_img1.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

            local noRankLb = GetTTFLabelWrap(getlocal("bestMixer_need_no"),22,CCSizeMake(bgWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noRankLb:setAnchorPoint(ccp(0.5,0.5))
            noRankLb:setPosition(bgWidth/2,bgHeight/2)
            self.contentBg:addChild(noRankLb,2)
        end
    end
    showTvHandler()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 10, self.dialogHeight-10)
    
    local function infoHandler()
        PlayEffect(audioCfg.mouseClick)
        bestMixerVoApi:showPropDetailDialog(self.layerNum+1,propConfig.type,propData.key,propData)
    end
    local tipItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", infoHandler)
    tipItem:setAnchorPoint(ccp(1,0.5))
    tipItem:setPosition(self.dialogWidth-15,self.dialogHeight-80)

    local needItem
    -- 我要
    local function needHandler()
        PlayEffect(audioCfg.mouseClick)
        if bestMixerVoApi:getINeedFlag()~=nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_need_prompt"),28)
            do return end
        end
        local function selectCallBack(selectText)
            local function needCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                showTvHandler()
                eventDispatcher:dispatchEvent("bestMixer.putIn.refresh",{key=itemKey,oType=1})
                if needItem then
                    needItem:setEnabled(false)
                end
            end
            bestMixerVoApi:requestItemNeed(needCallBack,itemKey,selectText)
        end
        bestMixerVoApi:showSelectTextSmallDialog(self.layerNum+1,selectCallBack)
    end
    needItem = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", needHandler, 2, getlocal("bestMixer_i_need"), 22)
    needItem:setAnchorPoint(ccp(0.5, 0.5))
    needItem:setPosition(self.dialogWidth/2, 50)
    if bestMixerVoApi:getINeedFlag()~=nil then
        needItem:setEnabled(false)
    end

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(needItem, 10)
    closeBtn:addChild(tipItem, 10)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn,10)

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
end

function bestMixerNeedListSD:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil

    self = nil
end
