alienWeaponStoneDialogTab3={}

function alienWeaponStoneDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer = nil
    nc.parent = nil
    nc.layerNum = nil

    nc.selectStoneVo = nil -- 选择的宝石数据
    nc.selectStoneBgSp = nil -- 选择的宝石bg
    nc.selectStoneEffectLb = nil -- 选择的宝石效果

    nc.isShowActionLayer = false -- 当前是否显示洗练动画layer
    nc.slotTv = nil -- 宝石拉霸的tv

    
    nc.turnSingleAreaH = 180 -- 转动区域每个图标占的高度
    nc.turnNum = 5 -- 转动区域个数
    nc.playIds = nil -- 播放动画最终停止的位置
    nc.state = 0 -- 0 正常 1 点击抽取 2 后台返回结果 3 动画播放结束
    nc.spTb={}
    nc.selectPositionY=0
    nc.spTbSpeed=nil
    nc.moveDis=0
    nc.isStop=nil
    nc.moveDisNum=200

    nc.showSkillTb = {}
    nc.doorMoving = false

    return nc
end

function alienWeaponStoneDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local funcBg = CCSprite:create("public/alienStone/alien_stone_func_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    funcBg:setAnchorPoint(ccp(0.5,1))
    funcBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-145)
    self.bgLayer:addChild(funcBg)

    self.initBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.initBg:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
    self.initBg:setAnchorPoint(ccp(0,0))
    self.initBg:setPosition(ccp(0,0))
    self.initBg:setOpacity(0)
    self.bgLayer:addChild(self.initBg)

    local centerBgSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_icon_bg.png")
    centerBgSp:setAnchorPoint(ccp(0.5,0.5))
    centerBgSp:setPosition(G_VisibleSizeWidth/2,funcBg:getPositionY()-funcBg:getContentSize().height/2+40)
    self.initBg:addChild(centerBgSp,2)

    local leftHandSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_hand_2.png")
    leftHandSp:setAnchorPoint(ccp(0,1))
    leftHandSp:setPosition(0,centerBgSp:getPositionY())
    self.initBg:addChild(leftHandSp,1)

    local rightHandSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_hand_1.png")
    rightHandSp:setAnchorPoint(ccp(1,1))
    rightHandSp:setPosition(G_VisibleSizeWidth,centerBgSp:getPositionY()+centerBgSp:getContentSize().height/2)
    self.initBg:addChild(rightHandSp,1)

    local diffY = 45

    self.selectStoneBgSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png",function()end)
    self.selectStoneBgSp:setTag(11)
    self.selectStoneBgSp:setPosition(centerBgSp:getPositionX(),centerBgSp:getPositionY()+15)
    self.initBg:addChild(self.selectStoneBgSp,3)

    self.effectBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    self.effectBgSp:setContentSize(CCSizeMake(self.effectBgSp:getContentSize().width+20,self.effectBgSp:getContentSize().height))
    self.effectBgSp:setAnchorPoint(ccp(0.5,1))
    self.effectBgSp:setPosition(centerBgSp:getPositionX(),centerBgSp:getPositionY()-centerBgSp:getContentSize().height/2+60)
    self.effectBgSp:setVisible(false)
    self.initBg:addChild(self.effectBgSp,3)

    self.selectStoneEffectLb = GetTTFLabelWrap(getlocal("alliance_info_content"),20,CCSizeMake(self.effectBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.selectStoneEffectLb:setAnchorPoint(ccp(0.5,0.5))
    self.selectStoneEffectLb:setPosition(getCenterPoint(self.effectBgSp))
    self.effectBgSp:addChild(self.selectStoneEffectLb)

    
    local function onWashFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectStoneVo==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        self:switchLayer()
    end
    local fontSize = 25
    if G_isLongLanguage()==true then
        fontSize = 18
    end
    local washStr=getlocal("allianceWar_enter")..getlocal("aw_stone_wash")
    if G_getCurChoseLanguage()=="de" and G_getCurChoseLanguage()=="es" then
        washStr=getlocal("allianceWar_enter")
    end
    local washItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onWashFunc,nil,washStr,fontSize)
    washItem:setScale(0.8)
    washItem:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-610+diffY))

    local btnMenu = CCMenu:createWithItem(washItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.initBg:addChild(btnMenu)

    local function onInfoFunc()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("aw_stone_wash_info_3"),getlocal("aw_stone_wash_info_2"),getlocal("aw_stone_wash_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("ladder_help_btn.png","ladder_help_btn_down.png","ladder_help_btn_down.png",onInfoFunc)
    infoItem:setPosition(ccp(self.bgLayer:getContentSize().width-55,G_VisibleSizeHeight-180))

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu,3)

    self:initWashLayer()

    local function refreshListener(event,data)
        self:refreshStone(data,true)
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.stone.wash",refreshListener)

    base:addNeedRefresh(self)

    return self.bgLayer
end

-- 进行一次洗练
function alienWeaponStoneDialogTab3:washHandler()
    -- 需要消耗的道具
    local propId = alienStoneCfg.others.renewItem
    propId = string.sub(propId,7,string.len(propId))
    local costCfg = propCfg[propId]
    local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))

    if propNum<alienStoneCfg.others.renewNum then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_prop"),28)
        do return end
    end

    -- 进入洗练状态
    self.state = 1

    local function wasCallBack(data)
        bagVoApi:useItemNumId(tonumber(RemoveFirstChar(propId)),alienStoneCfg.others.renewNum)
        propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
        if self.costNumLb then
            self.costNumLb:setString(FormatNumber(propNum).." / "..alienStoneCfg.others.renewNum)
            if propNum<alienStoneCfg.others.renewNum then
                self.costNumLb:setColor(G_ColorRed)
            end
        end
        if data.randskills then
            self.showSkillTb = {}
            for k,v in pairs(data.randskills) do
                for kk,vv in pairs(v) do
                    local skillVo = {}
                    skillVo.key = kk
                    skillVo.value = vv
                    self.showSkillTb[k] = skillVo
                end
            end
        end
        if self.slotTv then
            self.slotTv:reloadData()
            -- 调整位置
            -- local tvHeight = self.turnSingleAreaH * self.turnNum
            local recordPoint=self.slotTv:getRecordPoint()
            recordPoint.y = -self.turnSingleAreaH/2
            self.slotTv:recoverToRecordPoint(recordPoint)
        end
        self.playIds = 1
        self:startPalyAnimation()
    end
    alienWeaponStoneVoApi:requestWashStone(wasCallBack,self.selectStoneVo.tid)
end

-- 选择两块宝石
function alienWeaponStoneDialogTab3:refreshStone(data,flag)
        
    self.showSkillTb = {}

    if flag==true and self.isShowActionLayer==true then
        self:switchLayer()
    end

    if data==nil then

        self.selectStoneVo = nil

        if self.selectStoneBgSp then
            self.selectStoneBgSp:removeAllChildrenWithCleanup(true)
        end

        if self.selectStoneEffectLb then
            self.selectStoneEffectLb:setString("")
        end

        self.effectBgSp:setVisible(false)
    else
        self.selectStoneVo = data

        if self.selectStoneBgSp then
            self.selectStoneBgSp:removeAllChildrenWithCleanup(true)
            local function clickStoneFunc()
                eventDispatcher:dispatchEvent("alienWeapon.stone.wash")
            end
            local stoneSp1 = alienWeaponStoneVoApi:getStoneIcon(clickStoneFunc,data,true)
            stoneSp1:setPosition(getCenterPoint(self.selectStoneBgSp))
            stoneSp1:setTouchPriority(-(self.layerNum-1)*20-5)
            self.selectStoneBgSp:addChild(stoneSp1)
        end

        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(data.id)

        if self.selectStoneEffectLb then
            local skillStr,colorIdx = alienWeaponStoneVoApi:getStoneSkillById(data.tid or data.id)
            self.selectStoneEffectLb:setString(skillStr)
            if colorIdx==0 then
                self.selectStoneEffectLb:setColor(G_ColorWhite)
            else
                self.selectStoneEffectLb:setColor(G_AccessoryColorTb[colorIdx])
            end
        end

        self.effectBgSp:setVisible(true)
    end
end

-- 初始化洗练动画界面
function alienWeaponStoneDialogTab3:initWashLayer()

    self.washActionBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.washActionBg:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
    self.washActionBg:setAnchorPoint(ccp(0,0))
    self.washActionBg:setPosition(ccp(-9999,0))
    self.washActionBg:setVisible(false)
    self.bgLayer:addChild(self.washActionBg)

    local lDirectSp = CCSprite:createWithSpriteFrameName("alien_stone_direct.png")
    lDirectSp:setAnchorPoint(ccp(1,0.5))
    lDirectSp:setPosition(G_VisibleSizeWidth/2-60,self.washActionBg:getContentSize().height-145-250)
    self.washActionBg:addChild(lDirectSp)

    local rDirectSp = CCSprite:createWithSpriteFrameName("alien_stone_direct.png")
    rDirectSp:setFlipX(true)
    rDirectSp:setAnchorPoint(ccp(0,0.5))
    rDirectSp:setPosition(G_VisibleSizeWidth/2+60,self.washActionBg:getContentSize().height-145-250)
    self.washActionBg:addChild(rDirectSp)

    local function touchDialog()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.state == 2 then
            PlayEffect(audioCfg.mouseClick)
            self.state = 3
        end
    end
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-100)
    self.touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    self.touchDialogBg:setAnchorPoint(ccp(0,0))
    self.touchDialogBg:setPosition(-9999,0)
    self.washActionBg:addChild(self.touchDialogBg,1)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.slotTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(130,480),nil)
    self.slotTv:setAnchorPoint(ccp(0,0))
    self.slotTv:setPosition(ccp(G_VisibleSizeWidth/2-65,G_VisibleSizeHeight-145-480))
    self.slotTv:setMaxDisToBottomOrTop(0)
    self.washActionBg:addChild(self.slotTv,1)
end

function alienWeaponStoneDialogTab3:showSkillColorRange(skillId)
    if self.rDoorSp==nil then
        do return end
    end
    local posY = 0
    if self.skillColorBg==nil then
        self.skillColorBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
        self.skillColorBg:setContentSize(CCSizeMake(self.rDoorSp:getContentSize().width/2+20,180))
        self.skillColorBg:setAnchorPoint(ccp(0,1))
        self.skillColorBg:setPosition(10,self.rDoorSp:getContentSize().height-20)
        self.rDoorSp:addChild(self.skillColorBg,3)
    end

    for k=1,6 do
        local childSp = self.skillColorBg:getChildByTag(10+k)
        if childSp then
            childSp:removeFromParentAndCleanup(true)
        end
        local childSp1 = self.skillColorBg:getChildByTag(100+k)
        if childSp1 then
            childSp1:removeFromParentAndCleanup(true)
        end
    end

    local rangLb = GetTTFLabelWrap(getlocal("aw_stone_effect_range"),20,CCSizeMake(self.skillColorBg:getContentSize().width-6,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.skillColorBg:setContentSize(CCSizeMake(self.skillColorBg:getContentSize().width,180+rangLb:getContentSize().height+5))
    rangLb:setAnchorPoint(ccp(0,1))
    rangLb:setPosition(10,self.skillColorBg:getContentSize().height-10)
    rangLb:setTag(16)
    self.skillColorBg:addChild(rangLb)

    posY = self.skillColorBg:getContentSize().height-10-rangLb:getContentSize().height-5

    local showNum = 1
    for k=1,5 do
        local sRange,eRange = alienWeaponStoneVoApi:getStoneSkillColorRange(skillId,k)
        if sRange>0 then
            local skillBg = CCSprite:createWithSpriteFrameName("alien_stone_skill_bg_"..k..".png")
            skillBg:setAnchorPoint(ccp(0,1))
            skillBg:setPosition(10,posY-(skillBg:getContentSize().height+5)*(showNum-1))
            skillBg:setTag(10+k)
            self.skillColorBg:addChild(skillBg)

            if sRange<1 then
                sRange = (sRange*100).."%"
                eRange = (eRange*100).."%"
            end
            local rangLb = GetTTFLabel(sRange.."~"..eRange,20)
            rangLb:setAnchorPoint(ccp(0,0.5))
            rangLb:setPosition(skillBg:getPositionX()+skillBg:getContentSize().width+5,skillBg:getPositionY()-skillBg:getContentSize().height/2)
            rangLb:setTag(100+k)
            self.skillColorBg:addChild(rangLb)

            showNum = showNum + 1
        end
    end
end

-- 关门动画，显示洗练动画界面
function alienWeaponStoneDialogTab3:switchLayer()

    if self.doorMoving==true then
        do return end
    else
        self.doorMoving = true
    end

    if self.isShowActionLayer==false then
        self.showSkillTb = {}
    end

    if self.lDoorSp==nil then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.lDoorSp = CCSprite:create("public/alienStone/alien_stone_wash_door.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        self.lDoorSp:setAnchorPoint(ccp(1,1))
        self.lDoorSp:setFlipX(true)
        self.lDoorSp:setPosition(0,G_VisibleSizeHeight-145)
        self.bgLayer:addChild(self.lDoorSp,20)

        local function goBack()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local function onCancel()
                if self.isShowActionLayer==true then
                    self:switchLayer()
                end
            end
            if self:checkSaveWash()==true then
                local function onConfirm()
                    local function saveCallBack()
                        onCancel()
                    end
                    self:saveHandler(saveCallBack)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("aw_stone_effect_no_save"),nil,self.layerNum+1,nil,nil,onCancel)
            else
                onCancel()
            end
        end
        local goBackItem = GetButtonItem("alien_stone_go_back.png","alien_stone_go_back_down.png","alien_stone_go_back_down.png",goBack)
        goBackItem:setPosition(ccp(self.lDoorSp:getContentSize().width-100,self.lDoorSp:getContentSize().height-100))

        local function onWashFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            self:washHandler()
        end
        local washItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onWashFunc,nil,getlocal("aw_stone_wash"),25)
        washItem:setScale(0.8)
        washItem:setPosition(ccp(self.lDoorSp:getContentSize().width-100,100))

        -- 需要消耗的道具
        local propId = alienStoneCfg.others.renewItem
        propId = string.sub(propId,7,string.len(propId))
        local costCfg = propCfg[propId]
        local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
        if costCfg then
            local costPropSp = CCSprite:createWithSpriteFrameName(costCfg.icon)
            if costPropSp then
                costPropSp:setAnchorPoint(ccp(1,0.5))
                costPropSp:setPosition(ccp(washItem:getPositionX()-15,washItem:getPositionY()+washItem:getContentSize().height*0.8/2+40/2))
                costPropSp:setScale(40/costPropSp:getContentSize().height)
                self.lDoorSp:addChild(costPropSp)

                self.costNumLb = GetTTFLabelWrap(FormatNumber(propNum).." / "..alienStoneCfg.others.renewNum,22,CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                self.costNumLb:setAnchorPoint(ccp(0,0.5))
                self.costNumLb:setPosition(ccp(costPropSp:getPositionX(),costPropSp:getPositionY()))
                if propNum<alienStoneCfg.others.renewNum then
                    self.costNumLb:setColor(G_ColorRed)
                end
                self.lDoorSp:addChild(self.costNumLb)
            end
        end

        local btnMenu = CCMenu:createWithItem(goBackItem)
        btnMenu:addChild(washItem)
        btnMenu:setPosition(ccp(0,0))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        self.lDoorSp:addChild(btnMenu)
    else
        -- 需要消耗的道具
        local propId = alienStoneCfg.others.renewItem
        propId = string.sub(propId,7,string.len(propId))
        local costCfg = propCfg[propId]
        local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
        if self.costNumLb then
            self.costNumLb:setString(FormatNumber(propNum).." / "..alienStoneCfg.others.renewNum)
            if propNum<alienStoneCfg.others.renewNum then
                self.costNumLb:setColor(G_ColorRed)
            else
                self.costNumLb:setColor(G_ColorWhite)
            end
        end


        self.lDoorSp:setVisible(true)
    end

    if self.rDoorSp==nil then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.rDoorSp = CCSprite:create("public/alienStone/alien_stone_wash_door.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        self.rDoorSp:setAnchorPoint(ccp(0,1))
        self.rDoorSp:setPosition(G_VisibleSizeWidth,G_VisibleSizeHeight-145)
        self.bgLayer:addChild(self.rDoorSp,20)

        local function onSaveFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.showSkillTb[self.playIds]==nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_effect_no_change"),28)
                do return end
            end
            self:saveHandler()
        end
        local saveItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onSaveFunc,nil,getlocal("collect_border_save"),25)
        saveItem:setScale(0.8)
        saveItem:setPosition(ccp(100,100))

        local btnMenu = CCMenu:createWithItem(saveItem)
        btnMenu:setPosition(ccp(0,0))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        self.rDoorSp:addChild(btnMenu)
    else
        self.rDoorSp:setVisible(true)
    end

    local moveLen = G_VisibleSizeWidth/2
    local moveTime = 0.3
    if self.isShowActionLayer==true then
        moveTime = 0.15
    end
    local moveTo1 = CCMoveTo:create(moveTime,ccp(moveLen,G_VisibleSizeHeight-145))
    local moveTo2 = CCMoveTo:create(moveTime,ccp(moveLen,G_VisibleSizeHeight-145))

    local function setFinshFlag()
        if self.isShowActionLayer==false then
            if self.washActionBg then

                if self.slotTv then
                    self.slotTv:reloadData()
                    -- 调整位置
                    -- local tvHeight = self.turnSingleAreaH * self.turnNum
                    local recordPoint=self.slotTv:getRecordPoint()
                    recordPoint.y = -self.turnSingleAreaH/2
                    self.slotTv:recoverToRecordPoint(recordPoint)
                    if self.selectStoneVo and self.selectStoneVo.s then
                        self:showSkillColorRange(self.selectStoneVo.s)
                    end
                end

                self.washActionBg:setPositionX(0)
                self.washActionBg:setVisible(true)
                self.washActionBg:setOpacity(0)
            end
            if self.initBg then
                self.initBg:setPositionX(-9999)
                self.initBg:setVisible(false)
            end
        else
            if self.initBg then
                self.initBg:setPositionX(0)
                self.initBg:setVisible(true)
                self.initBg:setOpacity(0)
            end
            if self.washActionBg then
                self.washActionBg:setPositionX(-9999)
                self.washActionBg:setVisible(false)
            end
        end

        local moveLenBack = G_VisibleSizeWidth/2-110
        local moveTimeBack = 0.15
        if self.isShowActionLayer==true then
            moveLenBack = 0
            moveTimeBack = 0.3
        end

        if self.lDoorSp then
            local moveTo3 = CCMoveTo:create(moveTimeBack,ccp(moveLenBack,G_VisibleSizeHeight-145))
            self.lDoorSp:runAction(moveTo3)
        end
        moveLenBack = G_VisibleSizeWidth/2+110
        if self.isShowActionLayer==true then
            moveLenBack = G_VisibleSizeWidth
        end
        if self.rDoorSp then
            local moveTo4 = CCMoveTo:create(moveTimeBack,ccp(moveLenBack,G_VisibleSizeHeight-145))
            if self.isShowActionLayer==false then
                local function endAction()
                    self.doorMoving = false
                end
                local endActionFunc = CCCallFunc:create(endAction)
                local seq = CCSequence:createWithTwoActions(moveTo4,endActionFunc)
                self.rDoorSp:runAction(seq)
            else
                local function hideDoorSp()
                    if self.lDoorSp then
                        self.lDoorSp:setVisible(false)
                    end
                    if self.rDoorSp then
                        self.rDoorSp:setVisible(false)
                    end
                    self.doorMoving = false
                end
                local hideDoorFunc = CCCallFunc:create(hideDoorSp)
                local delayTime = CCDelayTime:create(0.25)
                local acArr = CCArray:create()
                acArr:addObject(moveTo4)
                acArr:addObject(delayTime)
                acArr:addObject(hideDoorFunc)
                local seq = CCSequence:create(acArr)
                self.rDoorSp:runAction(seq)
            end
        end
        self.isShowActionLayer = self.isShowActionLayer==false
    end
    local setFlagFunc = CCCallFunc:create(setFinshFlag)
    local delayTime = CCDelayTime:create(0.25)
    local acArr = CCArray:create()
    acArr:addObject(moveTo2)
    acArr:addObject(delayTime)
    acArr:addObject(setFlagFunc)
    local seq = CCSequence:create(acArr)

    self.lDoorSp:runAction(moveTo1)
    self.rDoorSp:runAction(seq)
end

function alienWeaponStoneDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(130,self.turnSingleAreaH * self.turnNum)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.selectStoneVo then

            local totalH = self.turnSingleAreaH * self.turnNum
            local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(self.selectStoneVo.id)
            local startId = 1
            for spIdx=1,self.turnNum do

                local posY = totalH - self.turnSingleAreaH*spIdx + 22

                local iconBg = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                iconBg:setAnchorPoint(ccp(0.5,1))
                iconBg:setPosition(ccp(65,posY))
                cell:addChild(iconBg)

                local stoneVo = G_clone(self.selectStoneVo)
                local skillStr,colorIdx = nil
                local hideSkill = false
                if self.showSkillTb[startId] then
                    skillStr,colorIdx = alienWeaponStoneVoApi:getStoneSkillByKey(self.showSkillTb[startId].key,self.showSkillTb[startId].value)
                    stoneVo.s = self.showSkillTb[startId].key
                    stoneVo.e = self.showSkillTb[startId].value
                else
                    if spIdx==3 and self.selectStoneVo then
                        skillStr,colorIdx = alienWeaponStoneVoApi:getStoneSkillByKey(self.selectStoneVo.s,self.selectStoneVo.e)
                        hideSkill = false
                    else
                        skillStr = "??????"
                        hideSkill = true
                    end
                end
                local icon = alienWeaponStoneVoApi:getStoneIcon(function()end,stoneVo,true,hideSkill)
                icon:setPosition(getCenterPoint(iconBg))
                iconBg:addChild(icon)

                local effectBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
                effectBgSp:setContentSize(CCSizeMake(120,effectBgSp:getContentSize().height))
                effectBgSp:setAnchorPoint(ccp(0.5,1))
                effectBgSp:setPosition(iconBg:getContentSize().width/2,-2)
                iconBg:addChild(effectBgSp,3)
                
                local stoneEffectLb = GetTTFLabelWrap(skillStr,20,CCSizeMake(effectBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                stoneEffectLb:setAnchorPoint(ccp(0.5,0.5))
                stoneEffectLb:setPosition(getCenterPoint(effectBgSp))
                if colorIdx and G_AccessoryColorTb[colorIdx] then
                    stoneEffectLb:setColor(G_AccessoryColorTb[colorIdx])
                end
                effectBgSp:addChild(stoneEffectLb)

                if spIdx==3 then
                    self.selectPositionY=iconBg:getPositionY() 
                end

                self.spTb[startId]={}
                self.spTb[startId].id=startId
                self.spTb[startId].sp=iconBg

                startId = startId + 1

                -- if startId > self.turnNum then
                --     startId = 1
                -- end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function alienWeaponStoneDialogTab3:fastTick()
    if self.state == 2 then
        if self.playIds ~= nil then
            self:moveSp(self.playIds)
        end
    elseif self.state == 3 then
        self:result(self.playIds)
        self:stopPlayAnimation()
    end
end

function alienWeaponStoneDialogTab3:startPalyAnimation()
    self.spTbSpeed=math.random(20,30)
    self.moveDis=0
    self.isStop=false
    self.state = 2
    self.touchDialogBg:setPositionX(0)
    self.touchDialogBg:setIsSallow(true) -- 点击事件屏蔽
end

function alienWeaponStoneDialogTab3:stopPlayAnimation()
    self.state = 0
    self.touchDialogBg:setPositionX(-9999)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
end

function alienWeaponStoneDialogTab3:moveSp(showIdx)
    self.moveDis=self.moveDis+1
    if self.moveDis>self.moveDisNum and self.isStop==false then
        if self.moveDis%20==0 then
            self.spTbSpeed=self.spTbSpeed-2 
            if self.spTbSpeed<=1 then
                self.spTbSpeed=1
            end
        end
    end

    for k,v in pairs(self.spTb) do
        v.sp:setPosition(ccp(v.sp:getPositionX(),v.sp:getPositionY()-self.spTbSpeed))
        if v.sp:getPositionY()<=-self.turnSingleAreaH then -- 位置到最下面隐藏的位置后，需要把位置调到最上面
            local key = k+1
            if key==6 then
                key=1
            end
            v.sp:setPosition(ccp(v.sp:getPositionX(),self.spTb[key].sp:getPositionY()+self.turnSingleAreaH))
        end
        if self.moveDis>self.moveDisNum and v.id==showIdx and v.sp:getPositionY()==self.selectPositionY and self.isStop== false then
            self.spTbSpeed=0
            self.isStop=true
            self:fuwei(v.id,self.spTb)
        end
    end

    if self.isStop==true then
        self.state = 3
        print("动画播放结束： ", self.state)
    end
end

function alienWeaponStoneDialogTab3:fuwei(key,tb)
    local tbP = {}--{22,142,262,382,502}
    -- local totalH = self.turnSingleAreaH * self.turnNum
    for k=1,self.turnNum do
        tbP[k] = 22 + self.turnSingleAreaH*(k-1)
    end
    local sp1Key = key+1
    if sp1Key==6 then
        sp1Key=1
    end

    local sp1 = tolua.cast(tb[sp1Key].sp,"CCNode")
    sp1:setPosition(ccp(sp1:getPositionX(),tbP[2]))

    local sp2Key = key+2
    if sp2Key==6 then
        sp2Key=1
    end
    local sp2 = tolua.cast(tb[sp2Key].sp,"CCNode")
    sp2:setPosition(ccp(sp2:getPositionX(),tbP[1]))


    local sp3Key = key-1
    if sp3Key==0 then
        sp3Key=5
    end
    local sp3 = tolua.cast(tb[sp3Key].sp,"CCNode")
    sp3:setPosition(ccp(sp3:getPositionX(),tbP[4]))

    local sp4Key = key-2
    if sp4Key==0 then
        sp4Key=5
    end
    if sp4Key==-1 then
        sp4Key=4
    end
    local sp4 = tolua.cast(tb[sp4Key].sp,"CCNode")
    sp4:setPosition(ccp(sp4:getPositionX(),tbP[5]))
end

function alienWeaponStoneDialogTab3:result(showIdx)
    self.spTbSpeed=0
    self.isStop=true
    for k,v in pairs(self.spTb) do
        if v.id==showIdx then
            v.sp:setPositionY(self.selectPositionY)
            self.lastSlotIdx = v.id
            self:fuwei(v.id,self.spTb)
            -- 刷新区间
            self:showSkillColorRange(self.showSkillTb[self.playIds].key)
        end
    end
end

-- 检查是否有没保存的洗练属性
function alienWeaponStoneDialogTab3:checkSaveWash()
    if self.showSkillTb[self.playIds]~=nil then
        return true
    else
        return false
    end
end

function alienWeaponStoneDialogTab3:saveHandler(callBack)
    local function saveCallBack()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),28)
        self.showSkillTb = {}
        local newStoneVo = alienWeaponStoneVoApi:getStoneVoById(self.selectStoneVo.tid or self.selectStoneVo.id)
        if newStoneVo then
            self:refreshStone(newStoneVo)
        end
        -- 刷新背包
        eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
        if callBack then
            callBack()
        end
    end
    alienWeaponStoneVoApi:requestWashStoneSave(saveCallBack,self.selectStoneVo.tid,self.showSkillTb[self.playIds].key,self.showSkillTb[self.playIds].value)
end

function alienWeaponStoneDialogTab3:tick()

end

function alienWeaponStoneDialogTab3:dispose()
    eventDispatcher:removeEventListener("alienWeapon.stone.wash",self.refreshListener)
    
    self.selectStoneVo = nil -- 选择的宝石数据
    self.selectStoneBgSp = nil -- 选择的宝石bg
    self.selectStoneEffectLb = nil -- 选择的宝石效果

    self.isShowActionLayer = nil -- 当前是否显示洗练动画layer
    self.slotTv = nil -- 宝石拉霸的tv

    self.turnSingleAreaH = nil
    self.turnNum = nil -- 转动区域个数
    self.playIds = nil -- 播放动画最终停止的位置
    self.state = nil -- 0 正常 1 点击抽取 2 后台返回结果 3 动画播放结束
    self.spTb = nil
    self.selectPositionY = nil
    self.spTbSpeed = nil
    self.moveDis = nil
    self.isStop = nil
    self.moveDisNum = nil

    self.showSkillTb = nil
    self.doorMoving = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.layerNum = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alien_stone_wash_door.jpg")
end


