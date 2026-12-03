-- 伟大航线 部队信息 (通用小面板，其它功能也在用：巅峰竞技场，军团集结)
greatRouteTroopInfoSmallDialog=smallDialog:new()
function greatRouteTroopInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function greatRouteTroopInfoSmallDialog:init(layerNum,parent,troop)

    troop = troop or {}

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 550
    self.dialogHeight = 600

    local diffHeight = 80
    if troop.peakArenaIdx~=nil then
        self.dialogHeight = 650
        diffHeight = 130
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5,0.5))
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_scout_troop_info"),titleFontSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth-14,self.dialogHeight-diffHeight))
    contentBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    dialogBg:addChild(contentBg)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-30,self.dialogHeight-diffHeight))
    blackBg:setPosition(ccp(15,self.dialogHeight-60))
    blackBg:setOpacity(0)
    blackBg:setScale(0.75)
    dialogBg:addChild(blackBg)

    if troop.heroList then
        heroVoApi:setHeroListForDisplay(1002, troop.heroList)
    end
    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(1002,blackBg,layerNum,switchTab,nil,nil,true,blackBg:getContentSize().height*blackBg:getScale()+55)
    if troop and troop.troops then
        G_updateSelectTankLayer(1002,blackBg,layerNum,1,troop.troops,troop.hero,troop.equip,troop.plane,troop.equipSkill,troop.aitroops, troop.airship, troop.mecha)
    end

    if troop.peakArenaIdx then
        local function challengeHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if peakArenaVoApi:checkPeakStatus1(1)==false then
                do return end
            end
            if peakArenaVoApi:checkPeakStatus2(3)==false then
                do return end
            end
            if peakArenaVoApi:checkCanBattle()==false then
                do return end
            end
            peakArenaVoApi:showSetTroopDialog(self.layerNum+1,troop.peakArenaIdx,1)
            self:close()
        end
        local challengeItem = GetButtonItem6("newUI_btn4.png",challengeHandler,getlocal("alliance_challenge_fight"),G_getLS(20,16),nil,120)
        challengeItem:setAnchorPoint(ccp(0.5,0))
        challengeItem:setPosition(self.dialogWidth/2,18)

        local operatorBtn=CCMenu:createWithItem(challengeItem)
        operatorBtn:setPosition(0,0)
        operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        dialogBg:addChild(operatorBtn)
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

function greatRouteTroopInfoSmallDialog:dispose()
    heroVoApi:setHeroListForDisplay(1002, nil)
    AITroopsFleetVoApi:clearAITroops()
    if G_editLayer and G_editLayer[1002] and G_editLayer[1002].dispose then
        G_editLayer[1002]:dispose()
    end
    -- AITroopsFleetVoApi:setAITroopsByType(1002, {0,0,0,0,0,0})
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil

    self = nil
end




