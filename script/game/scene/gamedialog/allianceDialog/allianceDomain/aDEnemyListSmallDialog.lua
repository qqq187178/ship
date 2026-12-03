-- 公海争夺战 敌军来袭列表
aDEnemyListSmallDialog=smallDialog:new()
function aDEnemyListSmallDialog:new(loadPlist)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight = 650

    self.loadPlist = loadPlist
    if self.loadPlist==true then
        G_ap("public/allianceDomain/allianceDomainImage2")
    end

    return nc
end

function aDEnemyListSmallDialog:init(layerNum,troopData)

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

    local titleLb=GetTTFLabel(getlocal("allianceDomain_war_troop_title_3"),titleFontSize)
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
        self:close()
        local posX,posY = allianceDomainVoApi:getAreaPos()
        if posX and posY then
            allianceDomainVoApi:createHandler(posX,posY)
        end
    end
    local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,getlocal("story_gotoBase"),23)
    operateItem:setAnchorPoint(ccp(0.5,0.5))
    operateItem:setScale(0.85)
    operateItem:setPosition(ccp(self.dialogWidth/2,45))

    local btnMenu=CCMenu:createWithItem(operateItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-80-80))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local headStr = {getlocal("allianceDomain_war_mem_idx"),getlocal("allianceDomain_war_enemy_target"),getlocal("alliance_scene_button_info_name"),getlocal("ac_wsjkh_tab3_lb1")}
    local headPosX = {45,165,300,445}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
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
            troopVo = Split(troopVo,"-")
            if troopVo then
                
                local indexLb = GetTTFLabelWrap(idx+1,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                indexLb:setAnchorPoint(ccp(0.5,0.5))
                indexLb:setPosition(headPosX[1],cellHeight/2)
                cell:addChild(indexLb)

                local targetLb = GetTTFLabelWrap(allianceDomainVoApi:getBuildNameForWorld(troopVo[1]),fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                targetLb:setAnchorPoint(ccp(0.5,0.5))
                targetLb:setPosition(headPosX[2],cellHeight/2)
                cell:addChild(targetLb)

                local nameLb = GetTTFLabelWrap(troopVo[3],fontSize,CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(headPosX[3],cellHeight/2)
                cell:addChild(nameLb)

                local aNameLb = GetTTFLabelWrap(troopVo[2],fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                aNameLb:setAnchorPoint(ccp(0.5,0.5))
                aNameLb:setPosition(headPosX[4],cellHeight/2)
                cell:addChild(aNameLb)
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

function aDEnemyListSmallDialog:dispose()
    if self.loadPlist==true then
        G_rp("public/allianceDomain/allianceDomainImage2")
    end
    self.loadPlist = nil
    self = nil
end




