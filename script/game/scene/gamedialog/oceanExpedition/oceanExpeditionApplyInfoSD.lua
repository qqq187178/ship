-- 远洋出征 竞选信息小面板
oceanExpeditionApplyInfoSD=smallDialog:new()
function oceanExpeditionApplyInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750

    return nc
end

function oceanExpeditionApplyInfoSD:init(layerNum,parent,masterType)

    self.layerNum=layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("oceanExpedition_sign_title_"..masterType),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-65-155))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local headStr = {getlocal("alliance_scene_rank"),getlocal("RankScene_name"),getlocal("RankScene_level"),getlocal("city_info_power")}
    local headPosX = {45,200,350,450}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        headTitleLb:setAnchorPoint(ccp(0.5,1))
        headTitleLb:setPosition(headPosX[k],blackBg:getContentSize().height-10)
        headTitleLb:setColor(ccc3(140,221,255))
        blackBg:addChild(headTitleLb,2)
    end

    local cellWidth = self.dialogWidth 
    local cellHeight = 60
    local memberList = oceanExpeditionVoApi:getApplyInfoList(masterType)
    local cellNum = SizeOfTable(memberList)
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local memberVo = memberList[idx+1]
            if memberVo then
                
                local indexLb = GetTTFLabelWrap(idx+1,fontSize,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                indexLb:setAnchorPoint(ccp(0.5,0.5))
                indexLb:setPosition(headPosX[1],cellHeight/2)
                cell:addChild(indexLb)

                local nameLb = GetTTFLabelWrap(memberVo.nickname,fontSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(headPosX[2],cellHeight/2)
                cell:addChild(nameLb)

                local levelLb = GetTTFLabelWrap(memberVo.level,fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                levelLb:setAnchorPoint(ccp(0.5,0.5))
                levelLb:setPosition(headPosX[3],cellHeight/2)
                cell:addChild(levelLb)

                local forceLb = GetTTFLabelWrap(FormatNumber(tonumber(memberVo.fc)),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                forceLb:setAnchorPoint(ccp(0.5,0.5))
                forceLb:setPosition(headPosX[4],cellHeight/2)
                cell:addChild(forceLb)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth,blackBg:getContentSize().height-10-40),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,120))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    
    local myRank = 0
    for k,v in pairs(memberList) do
        if tonumber(v.uid)==playerVoApi:getUid() then
            myRank = k
        end
    end
    local descStr = getlocal("oceanExpedition_sign_desc_"..masterType,{cellNum,myRank})
    if myRank==0 then
        getlocal("oceanExpedition_sign_desc_4",{cellNum})
    end

    local descLbTv=G_LabelTableView(CCSizeMake(blackBg:getContentSize().width-40,70),descStr,fontSize,kCCTextAlignmentLeft,G_ColorServerLocalBlue)
    descLbTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    descLbTv:setAnchorPoint(ccp(0,0))
    descLbTv:setPosition(20,75)
    dialogBg:addChild(descLbTv)

    if masterType==1 or masterType==2 then
        -- 取消竞选
        local function cancelHandler( ... )
            PlayEffect(audioCfg.mouseClick)
            local function cancelCallBack( ... )
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_9"),28)
                self:close()
                if parent and parent.initTopContent then
                    parent:initTopContent()
                end
            end
            oceanExpeditionVoApi:requestCancelMaster(cancelCallBack)
        end
        local cancelItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",cancelHandler,nil,getlocal("oceanExpedition_sign_applyCancel"),25)
        cancelItem:setAnchorPoint(ccp(0.5,0.5))
        cancelItem:setScale(0.7)
        cancelItem:setPosition(ccp(self.dialogWidth/2,40))

        local btnMenu=CCMenu:createWithItem(cancelItem)
        btnMenu:setTouchPriority(-(layerNum-1)*20-6)
        btnMenu:setPosition(ccp(0,0))
        dialogBg:addChild(btnMenu,1)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function oceanExpeditionApplyInfoSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end




