-- 公海争夺战 驻防部队列表
aDTroopListSmallDialog=smallDialog:new()
function aDTroopListSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight = 650

    return nc
end

function aDTroopListSmallDialog:init(layerNum,parent,landData,troopData)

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
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_war_troop_title_1"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local function operateHandler()
        PlayEffect(audioCfg.mouseClick)
        -- 判断我方参战条件
        if allianceDomainVoApi:checkBaseNeedForSelf()==false then
            do return end
        end
        if allianceDomainVoApi:checkBuildCanBattle(landData.name)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_build_not_join"),28)
            do return end
        end
        if allianceDomainVoApi:getBuildStatusOfWar(landData.id)==2 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_build_destroy"),28)
            do return end
        end
        if allianceDomainVoApi:getDomainWarTroopLeftNum()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_slot_no_num"),28)
            do return end
        end
        allianceDomainVoApi:showAttackDialog(self.layerNum+1,landData,2)
        local function closeSelfAndParent()
            self:close()
            if parent and parent.close then
                parent:close()
            end 
        end
        local delayTime = CCDelayTime:create(0.5)
        local closeFunc = CCCallFunc:create(closeSelfAndParent)
        local seq = CCSequence:createWithTwoActions(delayTime,closeFunc)
        self.bgLayer:runAction(seq)
    end
    local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,getlocal("allianceDomain_war_help"),23)
    operateItem:setAnchorPoint(ccp(0.5,0.5))
    operateItem:setScale(0.85)
    operateItem:setPosition(ccp(self.dialogWidth/2,45))

    local btnMenu=CCMenu:createWithItem(operateItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    local leftTroopNumLb = GetTTFLabelWrap(getlocal("allianceDomain_left_troop_num",{allianceDomainVoApi:getDomainWarTroopLeftNum()}),fontSize,CCSizeMake(self.dialogWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    leftTroopNumLb:setAnchorPoint(ccp(0.5,0))
    leftTroopNumLb:setPosition(self.dialogWidth/2,operateItem:getPositionY()+operateItem:getContentSize().height/2*0.85+5)
    dialogBg:addChild(leftTroopNumLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-80-leftTroopNumLb:getPositionY()-leftTroopNumLb:getContentSize().height))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local headStr = {getlocal("allianceDomain_war_mem_idx"),getlocal("alliance_scene_button_info_name"),getlocal("ac_wsjkh_tab3_lb1"),getlocal("alliance_list_scene_operator")}
    local headPosX = {35,180,330,465}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        headTitleLb:setAnchorPoint(ccp(0.5,1))
        headTitleLb:setPosition(headPosX[k],blackBg:getContentSize().height-10)
        headTitleLb:setColor(ccc3(140,221,255))
        blackBg:addChild(headTitleLb,2)
    end

    local cellWidth = self.dialogWidth 
    local cellHeight = 60
    local cellNum = SizeOfTable(troopData)
    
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

            local troopVo = troopData[idx+1]
            if troopVo then
                
                local indexLb = GetTTFLabel(idx+1,fontSize)
                indexLb:setAnchorPoint(ccp(0.5,0.5))
                indexLb:setPosition(headPosX[1],cellHeight/2)
                cell:addChild(indexLb)

                local statusPic = "ad_troop_list_attack.png"
                if (idx+1)>allianceDomainWar.captureTroopLimit then
                    statusPic = "ad_troop_list_wait.png"
                end
                local statusSp = CCSprite:createWithSpriteFrameName(statusPic)
                statusSp:setAnchorPoint(ccp(0.5,0.5))
                statusSp:setPosition(82,cellHeight/2)
                cell:addChild(statusSp)

                local nameLb = GetTTFLabelWrap(troopVo[1],fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(headPosX[2],cellHeight/2)
                cell:addChild(nameLb)

                local powerLb = GetTTFLabelWrap(troopVo[2],fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                powerLb:setAnchorPoint(ccp(0.5,0.5))
                powerLb:setPosition(headPosX[3],cellHeight/2)
                if troopVo[2]~=playerVoApi:getPlayerAname() then
                    powerLb:setColor(G_ColorRed)
                    if titleLb then
                        titleLb:setString(getlocal("allianceDomain_war_troop_title_2"))
                    end
                end
                cell:addChild(powerLb)

                local function operateHandler()
                    if listTv and listTv:getIsScrolled()==true then
                        do return end
                    end
                    allianceDomainVoApi:ShowTroopDetailSmallDialog(self.layerNum+1,troopVo[3])
                end
                local operateItem=GetButtonItem("aD_small_btn.png","aD_small_btn_down.png","aD_small_btn_down.png",operateHandler,nil,getlocal("alliance_list_check_info"),22)
                operateItem:setAnchorPoint(ccp(0.5,0.5))
                operateItem:setPosition(ccp(headPosX[4],cellHeight/2))

                local btnMenu=CCMenu:createWithItem(operateItem)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                btnMenu:setPosition(ccp(0,0))
                cell:addChild(btnMenu,1)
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
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    if cellNum<=0 then
        local noRankLb = GetTTFLabelWrap(getlocal("allianceDomain_war_no_troop"),fontSize+2,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(self.dialogWidth/2,blackBg:getContentSize().height/2)
        blackBg:addChild(noRankLb)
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

function aDTroopListSmallDialog:dispose()
    
    self = nil
end




