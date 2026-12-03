-- 超时空补给舰 强化小面板
tenderUpgradeSmallDialog=smallDialog:new()
function tenderUpgradeSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750
    nc.dialogBg = nil

    return nc
end

function tenderUpgradeSmallDialog:init(layerNum,parent)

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
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    self.titleLb=GetTTFLabel(getlocal("upgrade"),titleFontSize)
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

function tenderUpgradeSmallDialog:refreshContent()

    if tenderVoApi:checkUpgradeMaxLevel()==true then
        self.dialogHeight = 400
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

    local function infoHandler()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",
            getlocal("tender_ship_info_3"),
            }
        for k=1,tenderCfg.main.maxIntensify do
            local attStr = tenderVoApi:getUpgreadeBigEffectStr(k)
            local showStr = k.."."..getlocal("upgrade").."+"..k..":"..attStr
            if k==tenderCfg.main.maxIntensify then
                showStr = showStr.."."
            else
                showStr = showStr..";"
            end
            table.insert(tabStr,showStr)
        end
        table.insert(tabStr,"\n")
        tabStr = G_reverseTable(tabStr)
        
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(self.dialogBg:getContentSize().width-25,self.dialogBg:getContentSize().height-95)

    local infoMenu=CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.dialogBg:addChild(infoMenu,1)

    local upgradeLv = tenderVoApi:getUpgradeLv()
    local upgradeLvLb=GetTTFLabel(getlocal("tender_name").."+"..upgradeLv,23)
    upgradeLvLb:setAnchorPoint(ccp(0.5,1))
    upgradeLvLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    self.dialogBg:addChild(upgradeLvLb)

    local shipSp = CCSprite:createWithSpriteFrameName("tender_ship.png")
    shipSp:setAnchorPoint(ccp(0.5,1))
    shipSp:setPosition(upgradeLvLb:getPositionX(),upgradeLvLb:getPositionY()-upgradeLvLb:getContentSize().height-10)
    self.dialogBg:addChild(shipSp)

    if tenderVoApi:checkUpgradeMaxLevel()==true then
        local maxUpgradeLb = GetTTFLabelWrap(getlocal("tender_upgrade_max_level"),G_t4,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maxUpgradeLb:setAnchorPoint(ccp(0.5,1))
        maxUpgradeLb:setPosition(shipSp:getPositionX(),shipSp:getPositionY()-shipSp:getContentSize().height-45)
        self.dialogBg:addChild(maxUpgradeLb)
        do return end
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-upgradeLvLb:getContentSize().height-shipSp:getContentSize().height-90-60))
    blackBg:setPosition(upgradeLvLb:getPositionX(),shipSp:getPositionY()-shipSp:getContentSize().height)
    self.dialogBg:addChild(blackBg)

    local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setContentSize(CCSize(blackBg:getContentSize().width,50))
    titleBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("tender_upgrade_next_effect"),G_t5)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb)

    local upgradeCfg = tenderCfg.intensify[upgradeLv+1]
    if upgradeCfg then

        local attStr = tenderVoApi:getUpgreadeBigEffectStr(upgradeLv+1)
    
        local upgradeEffectLb = GetTTFLabelWrap(attStr,G_t4,CCSizeMake(blackBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        upgradeEffectLb:setAnchorPoint(ccp(0.5,1))
        upgradeEffectLb:setPosition(titleBg:getPositionX(),titleBg:getPositionY()-titleBg:getContentSize().height-20)
        blackBg:addChild(upgradeEffectLb)

        local propTitleBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        propTitleBg:setAnchorPoint(ccp(0.5,1))
        propTitleBg:setContentSize(CCSize(blackBg:getContentSize().width,50))
        propTitleBg:setPosition(titleBg:getPositionX(),upgradeEffectLb:getPositionY()-upgradeEffectLb:getContentSize().height-20)
        blackBg:addChild(propTitleBg)

        local propTitleLb=GetTTFLabel(getlocal("tender_upgrade_need_prop"),G_t5)
        propTitleLb:setAnchorPoint(ccp(0.5,0.5))
        propTitleLb:setPosition(propTitleBg:getContentSize().width/2,propTitleBg:getContentSize().height/2)
        propTitleBg:addChild(propTitleLb)

        local canUpgrade = true
        -- 需要花费强化道具
        local costCfg = upgradeCfg.cost
        local costTb = FormatItem(costCfg)
        local cellWidth,cellHeight = 125,160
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
                local iconSp = G_getItemIcon(costTb[idx+1],100,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,100,20,true,true)
                iconSp:setPosition(cellWidth/2,cellHeight/2+30)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(iconSp)

                local hasNum = tenderVoApi:getResNumNow(costTb[idx+1].key)
                local numLb = GetTTFLabelWrap(FormatNumber(hasNum).."/"..FormatNumber(costTb[idx+1].num),G_t11,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                numLb:setAnchorPoint(ccp(0.5,1))
                numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-50-8)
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
        listTv:setPosition(5,propTitleBg:getPositionY()-propTitleBg:getContentSize().height-20-cellHeight)
        listTv:setMaxDisToBottomOrTop(80)
        blackBg:addChild(listTv)

        local function upgradeHandler()
            PlayEffect(audioCfg.mouseClick)
            local checkLv,needLv = tenderVoApi:checkUpgradeNeedLevel()
            if checkLv==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_upgrade_need_level",{tenderVoApi:getUpgradeLv()+1,needLv}),30)
                do return end
            end
            if canUpgrade==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_upgrade_not_enough"),30)
                do return end
            end
            local function callBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_upgrade_success"),30)
                self:refreshContent()
            end
            tenderVoApi:requestUpgrade(callBack)
        end
        local upgradeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",upgradeHandler,nil,getlocal("upgrade"),25)
        upgradeItem:setAnchorPoint(ccp(0.5,0.5))
        upgradeItem:setScale(0.8)
        upgradeItem:setPosition(ccp(self.dialogWidth/2,45))

        local btnMenu=CCMenu:createWithItem(upgradeItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        self.dialogBg:addChild(btnMenu,1)
    end
end

function tenderUpgradeSmallDialog:tick()
end

function tenderUpgradeSmallDialog:dispose()

    self.dialogBg = nil
    self.closeBtnItem = nil
    self.closeBtn = nil
    self.titleLb = nil
    self = nil
end




