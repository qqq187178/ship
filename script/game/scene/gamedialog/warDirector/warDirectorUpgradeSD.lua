-- 战争指挥部 升级建筑
warDirectorUpgradeSD=smallDialog:new()
function warDirectorUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 800
    nc.dialogBg = nil

    return nc
end

function warDirectorUpgradeSD:init(layerNum,parent,closeCallBack)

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
        if self.upgradeFlag==true and closeCallBack then
            closeCallBack()
        end
        return self:close()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    self.titleLb=GetTTFLabel(getlocal("warDirect_buildUpgrade"),titleFontSize)
    self.titleLb:setColor(titleFontColor)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(self.titleLb)

    self:refreshContent()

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

function warDirectorUpgradeSD:refreshContent()

    local isMaxLv = warDirectorVoApi:checkBuildLevelMax()

    if isMaxLv==true then
        self.dialogHeight = 550
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
        
        if self.closeBtn then
            self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
        end
        if self.titleLb then
            self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
        end
    end

    if self.dialogBg~=nil then
        self.dialogBg:removeFromParentAndCleanup(true)
        self.dialogBg = nil
    end
    self.dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,1,1),function()end)
    self.dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.dialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.dialogBg:setOpacity(0)
    self.bgLayer:addChild(self.dialogBg)

    local buildIconSp = CCSprite:createWithSpriteFrameName("warDirector_build.png")
    buildIconSp:setAnchorPoint(ccp(0.5,1))
    buildIconSp:setPosition(self.dialogWidth/2,self.dialogHeight-110)
    buildIconSp:setScale(150/buildIconSp:getContentSize().height)
    self.dialogBg:addChild(buildIconSp)

    local buildTopSp = CCSprite:createWithSpriteFrameName("warDirect_actionA_0.png")
    buildTopSp:setAnchorPoint(ccp(0.5,0.5))
    buildTopSp:setPosition(buildIconSp:getContentSize().width/2,buildIconSp:getContentSize().height/2+95)
    buildIconSp:addChild(buildTopSp)

    local buildLv = warDirectorVoApi:getBuildLevel()
    local lvStr = G_LV()..buildLv
    if isMaxLv==true then
        lvStr = lvStr.." ("..getlocal("donatePointMax")..")"
    else
        lvStr = lvStr.." -> "..G_LV()..(buildLv+1)
    end
    local upgradeLvLb=GetTTFLabelWrap(lvStr,G_t5,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    upgradeLvLb:setAnchorPoint(ccp(0.5,1))
    upgradeLvLb:setPosition(buildIconSp:getPositionX(),buildIconSp:getPositionY()-buildIconSp:getContentSize().height*buildIconSp:getScale())
    self.dialogBg:addChild(upgradeLvLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    local blackHeight = upgradeLvLb:getPositionY()-upgradeLvLb:getContentSize().height-10
    if isMaxLv==true then
        blackHeight = blackHeight - 25
    else
        blackHeight = blackHeight - 90
    end
    blackBg:setContentSize(CCSize(self.dialogWidth-4,blackHeight))
    blackBg:setPosition(buildIconSp:getPositionX(),upgradeLvLb:getPositionY()-upgradeLvLb:getContentSize().height-10)
    self.dialogBg:addChild(blackBg)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height-15)
    blackBg:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("newhero_hero_detail"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+5)
    titleBg:addChild(titleLb)

    local sysAttTb = warDirectorVoApi:getSystemAddAtt(buildLv)
    local sysNextAttTb = nil
    if isMaxLv==false then
        sysNextAttTb = warDirectorVoApi:getSystemAddAtt(buildLv+1)
    end
    local attPosY = titleBg:getPositionY()-titleBg:getContentSize().height-15
    local buffNameSize = G_getCurChoseLanguage()=="ja" and 18 or 20
    for k,v in pairs(sysAttTb) do
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(buffNameSize,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        attNameLb:setAnchorPoint(ccp(0,1))
        attNameLb:setPosition(((k+1)%2)*(blackBg:getContentSize().width/2-20),attPosY)
        attNameLb:setColor(G_subTitleColor)
        blackBg:addChild(attNameLb)

        local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(buffNameSize,16))
        attValueLb:setAnchorPoint(ccp(0,0.5))
        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
        blackBg:addChild(attValueLb)

        if sysNextAttTb and sysNextAttTb[k] then
            local skinAddAttLb = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(sysNextAttTb[k][1],sysNextAttTb[k][2],true)..")",G_getLS(20,16))
            skinAddAttLb:setAnchorPoint(ccp(0,0.5))
            skinAddAttLb:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+15,attValueLb:getPositionY())
            skinAddAttLb:setColor(G_ColorEquipGreen)
            blackBg:addChild(skinAddAttLb)
        end

        if k%2==0 then
            attPosY = attPosY - attNameLb:getContentSize().height - G_getLS(10,15)
        end
    end

    if isMaxLv==false then
        local buildCfg = warDirectorVoApi:getBuildCfg(buildLv+1)
        if buildCfg then

            local propTitleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            propTitleBg:setAnchorPoint(ccp(0.5,1))
            propTitleBg:setPosition(titleBg:getPositionX(),attPosY-15)
            blackBg:addChild(propTitleBg)

            local propTitleLb=GetTTFLabel(getlocal("heroUpgradeCost"),G_getLS(22,18))
            propTitleLb:setAnchorPoint(ccp(0.5,0.5))
            propTitleLb:setPosition(propTitleBg:getContentSize().width/2,propTitleBg:getContentSize().height/2+5)
            propTitleBg:addChild(propTitleLb)

            local canUpgrade = true
            -- 需要花费强化道具
            local costCfg = buildCfg.cost
            local costTb = FormatItem(costCfg)
            local cellWidth,cellHeight = 125,120
            local cellNum = SizeOfTable(costTb)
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

                    local function checkTvScroll()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end
                    local iconSp = G_getItemIcon(costTb[idx+1],80,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,80,20,true,true)
                    iconSp:setAnchorPoint(ccp(0.5,1))
                    iconSp:setPosition(cellWidth/2,cellHeight-3)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    cell:addChild(iconSp)

                    local hasNum = warDirectorVoApi:getPropNumFromBag(costTb[idx+1].key)
                    local numLb = GetTTFLabelWrap(FormatNumber(hasNum).."/"..FormatNumber(costTb[idx+1].num),20,CCSizeMake(115,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    numLb:setAnchorPoint(ccp(0.5,0))
                    numLb:setPosition(iconSp:getPositionX(),5)
                    cell:addChild(numLb)

                    if hasNum<costTb[idx+1].num then
                        canUpgrade = false
                        numLb:setColor(G_ColorRedFlower)
                    else
                        numLb:setColor(G_ColorEquipGreen)
                    end

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
            listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-10,cellHeight),nil)
            listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            listTv:setAnchorPoint(ccp(0,0))
            listTv:setPosition(5,propTitleBg:getPositionY()-propTitleBg:getContentSize().height-15-cellHeight)
            listTv:setMaxDisToBottomOrTop(80)
            blackBg:addChild(listTv)

            local function upgradeHandler()
                PlayEffect(audioCfg.mouseClick)
                if canUpgrade==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_upgradePrompt"),30)
                    do return end
                end
                local function callBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        self.upgradeFlag = true
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_upgrade_success"),30)
                        self:refreshContent()
                    end
                end
                socketHelper:warDirectorBuildUnlock(callBack)
            end
            local btnPic = "BtnCancleSmall.png"
            local btnPicDown = "BtnCancleSmall_Down.png"
            if warDirectorVoApi:checkBuildCanUpgrade()==true then
                btnPic = "BtnRechargeSmall.png"
                btnPicDown = "BtnRechargeSmall_Down.png"
            end
            local upgradeItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,upgradeHandler,nil,getlocal("upgradeBuild"),25)
            upgradeItem:setAnchorPoint(ccp(0.5,0.5))
            upgradeItem:setScale(0.8)
            upgradeItem:setPosition(ccp(self.dialogWidth/2,45))

            local btnMenu=CCMenu:createWithItem(upgradeItem)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
            btnMenu:setPosition(ccp(0,0))
            self.dialogBg:addChild(btnMenu,1)
        end
    end
end

function warDirectorUpgradeSD:tick()
end

function warDirectorUpgradeSD:dispose()

    self.dialogBg = nil
    self.closeBtnItem = nil
    self.closeBtn = nil
    self.titleLb = nil
    self = nil
end




