alienWeaponStoneDialogTab2={}

function alienWeaponStoneDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer = nil
    nc.parent = nil
    nc.layerNum = nil

    nc.selectStoneVo = nil -- 选中的宝石数据

    nc.firStoneBgSp = nil -- 合成消耗的第一块宝石bg精灵
    nc.secStoneBgSp = nil -- 合成消耗的第二块宝石bg精灵
    nc.getStoneBgSp = nil -- 合成成功后获得的宝石bg精灵

    nc.beforeLb = nil -- 合成之前的属性
    nc.afterLb = nil -- 合成之后的属性

    nc.rewardLayer = nil -- 显示奖励的layer

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneActionImage1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneActionImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/storyOptimizeImage.plist")

    return nc
end

function alienWeaponStoneDialogTab2:init(layerNum,parent)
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

    self.centerBgSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_icon_bg.png")
    self.centerBgSp:setAnchorPoint(ccp(0.5,0.5))
    self.centerBgSp:setPosition(G_VisibleSizeWidth/2,funcBg:getPositionY()-funcBg:getContentSize().height/2+70)
    self.bgLayer:addChild(self.centerBgSp,2)

    local lDirectSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_direct.png")
    lDirectSp:setPosition(46,193)
    self.centerBgSp:addChild(lDirectSp,1)

    local rDirectSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_direct.png")
    rDirectSp:setFlipX(true)
    rDirectSp:setPosition(self.centerBgSp:getContentSize().width-46,193)
    self.centerBgSp:addChild(rDirectSp,1)

    local leftHandSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_hand_2.png")
    leftHandSp:setAnchorPoint(ccp(0,1))
    leftHandSp:setPosition(0,self.centerBgSp:getPositionY())
    self.bgLayer:addChild(leftHandSp,1)

    local rightHandSp = CCSprite:createWithSpriteFrameName("alien_stone_compose_hand_1.png")
    rightHandSp:setAnchorPoint(ccp(1,1))
    rightHandSp:setPosition(G_VisibleSizeWidth,self.centerBgSp:getPositionY()+self.centerBgSp:getContentSize().height/2)
    self.bgLayer:addChild(rightHandSp,1)

    local function onInfoFunc()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("aw_stone_compose_info_3"),getlocal("aw_stone_compose_info_2"),getlocal("aw_stone_compose_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("ladder_help_btn.png","ladder_help_btn_down.png","ladder_help_btn_down.png",onInfoFunc)
    infoItem:setPosition(ccp(self.bgLayer:getContentSize().width-55,G_VisibleSizeHeight-180))

    local function clickStoneBgFunc()
        
    end

    self.firStoneBgSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png",clickStoneBgFunc)
    self.firStoneBgSp:setTag(11)
    self.firStoneBgSp:setPosition(ccp(G_VisibleSizeWidth/3-10,self.centerBgSp:getPositionY()-25))
    self.bgLayer:addChild(self.firStoneBgSp,5)

    self.secStoneBgSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png",clickStoneBgFunc)
    self.secStoneBgSp:setTag(12)
    self.secStoneBgSp:setPosition(ccp(G_VisibleSizeWidth*2/3+10,self.firStoneBgSp:getPositionY()))
    self.bgLayer:addChild(self.secStoneBgSp,5)

    self.getStoneBgSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png",clickStoneBgFunc)
    self.getStoneBgSp:setTag(13)
    self.getStoneBgSp:setPosition(ccp(G_VisibleSizeWidth/2,self.centerBgSp:getPositionY()+self.centerBgSp:getContentSize().height/2-20))
    self.bgLayer:addChild(self.getStoneBgSp,4)

    self.changeBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    self.changeBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-100,100))
    self.changeBg:setAnchorPoint(ccp(0.5,1))
    self.changeBg:setPosition(self.centerBgSp:getPositionX(),self.centerBgSp:getPositionY()-self.centerBgSp:getContentSize().height/2+40)
    self.changeBg:setVisible(false)
    self.bgLayer:addChild(self.changeBg,4)

    self.beforeLb = GetTTFLabelWrap("",23,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.beforeLb:setPosition(ccp(self.changeBg:getContentSize().width/4,self.changeBg:getContentSize().height/2))
    self.changeBg:addChild(self.beforeLb)

    self.directSp = CCSprite:createWithSpriteFrameName("alien_stone_direct.png")
    self.directSp:setPosition(ccp(self.changeBg:getContentSize().width/2,self.changeBg:getContentSize().height/2))
    self.changeBg:addChild(self.directSp)

    self.afterLb = GetTTFLabelWrap("",23,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.afterLb:setPosition(ccp(self.changeBg:getContentSize().width*3/4+15,self.changeBg:getContentSize().height/2))
    self.changeBg:addChild(self.afterLb)

    local btnScale = 0.8

    -- 需要消耗的道具
    local propId = alienStoneCfg.others.upItem
    propId = string.sub(propId,7,string.len(propId))

    local function onPerfectFunc()
        if self.selectStoneVo==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(self.selectStoneVo.id)
        if stoneCfg.level>=9 and alienWeaponStoneVoApi:getMaxLevelStoneNum()>=alienStoneCfg.others.tenLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_stone_num_max",{alienStoneCfg.others.tenLimit}),28)
            do return end
        end
        local function requestOk(useProp,useGems)
            local function perfectCallBack(stoneData)
                if useProp>0 then
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(propId)),useProp)
                end
                if useGems>0 then
                    playerVoApi:setGems(playerVoApi:getGems()-useGems)
                end
                local forbidSp
                local function actionCallBack()
                    self:refreshStone()
                    eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
                    forbidSp:removeFromParentAndCleanup(true)
                    forbidSp = nil
                    -- 显示获得的宝石
                    local getNewStoneVo
                    for key,value in pairs(stoneData.combine) do
                        getNewStoneVo = alienWeaponStoneVoApi:getStoneVoById(key)
                    end
                    if getNewStoneVo then
                        self:showComposeReward(self.layerNum+1,getNewStoneVo)
                    end
                end
                -- 挡住所有触摸
                forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
                forbidSp:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
                forbidSp:setAnchorPoint(ccp(0,0))
                forbidSp:setPosition(ccp(0,0))
                forbidSp:setTouchPriority(-(self.layerNum-1)*20-100)
                forbidSp:setOpacity(0)
                self.bgLayer:addChild(forbidSp,100)

                self:showComposeAction(actionCallBack)
            end 
            alienWeaponStoneVoApi:requestComposeStone(perfectCallBack,self.selectStoneVo.id,useProp,useGems,2)
        end
        local usePropNum = alienStoneCfg.main[self.selectStoneVo.id].upNum
        local hasPropNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
        if hasPropNum<usePropNum then
            local diffNum = usePropNum-hasPropNum
            local needGems = diffNum*propCfg[propId].gemCost
            local function onConfirm()
                if playerVoApi:getGems()<needGems then
                    GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+1,needGems)
                else
                    requestOk(hasPropNum,needGems)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("aw_stone_compose_use_prompt",{needGems}),nil,self.layerNum+1)
        else
            requestOk(usePropNum,0)
        end
    end
    self.perfectItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onPerfectFunc,nil,getlocal("aw_stone_perfect_compose"),25)
    self.perfectItem:setScale(btnScale)
    self.perfectItem:setVisible(false)
    self.perfectItem:setPosition(ccp(-9999,G_VisibleSizeHeight-575))
    
    local costCfg = propCfg[propId]
    if costCfg then
        self.costPropSp = CCSprite:createWithSpriteFrameName(costCfg.icon)
        if self.costPropSp then
            self.costPropSp:setAnchorPoint(ccp(1,0.5))
            self.costPropSp:setPosition(ccp(self.perfectItem:getPositionX()-5,self.perfectItem:getPositionY()+self.perfectItem:getContentSize().height*btnScale/2+40/2))
            self.costPropSp:setScale(45/self.costPropSp:getContentSize().height)
            self.bgLayer:addChild(self.costPropSp)

            self.costNumLb = GetTTFLabelWrap("",23,CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            self.costNumLb:setAnchorPoint(ccp(0,0.5))
            self.costNumLb:setPosition(ccp(self.costPropSp:getPositionX(),self.costPropSp:getPositionY()))
            self.bgLayer:addChild(self.costNumLb)
        end
    end

    local function onOneKeyFunc()
        alienWeaponStoneVoApi:showStoneComposeSmallDialog(self.layerNum+1)
    end
    local fontSize = 25
    if G_isLongLanguage()==true then
        fontSize = 18
    end
    self.oneKeyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onOneKeyFunc,nil,getlocal("aw_stone_one_key_compose"),fontSize)
    self.oneKeyItem:setScale(btnScale)
    self.oneKeyItem:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-525))

    local function onComposeFunc()
        if self.selectStoneVo==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(self.selectStoneVo.id)
        if stoneCfg.level>=9 and alienWeaponStoneVoApi:getMaxLevelStoneNum()>=alienStoneCfg.others.tenLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_stone_num_max",{alienStoneCfg.others.tenLimit}),28)
            do return end
        end
        local function composeCallBack(stoneData)
            local forbidSp
            local function actionCallBack()
                self:refreshStone()
                eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
                forbidSp:removeFromParentAndCleanup(true)
                forbidSp = nil
                -- 合成失败，显示获得道具
                if stoneData.reward and SizeOfTable(stoneData.reward)>0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_result_2"),28)
                    local reward = FormatItem(stoneData.reward)
                    G_showRewardTip(reward)
                    eventDispatcher:dispatchEvent("alienWeapon.stone.refreshProp")
                else
                    -- 显示获得的宝石
                    local getNewStoneVo
                    for key,value in pairs(stoneData.combine) do
                        getNewStoneVo = alienWeaponStoneVoApi:getStoneVoById(key)
                    end
                    if getNewStoneVo then
                        self:showComposeReward(self.layerNum+1,getNewStoneVo)
                    end
                end
            end
            -- 挡住所有触摸
            forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            forbidSp:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
            forbidSp:setAnchorPoint(ccp(0,0))
            forbidSp:setPosition(ccp(0,0))
            forbidSp:setTouchPriority(-(self.layerNum-1)*20-100)
            forbidSp:setOpacity(0)
            self.bgLayer:addChild(forbidSp,100)
            -- 显示合成动画
            self:showComposeAction(actionCallBack)
        end
        alienWeaponStoneVoApi:requestComposeStone(composeCallBack,self.selectStoneVo.id,0,0,1)
    end
    self.composeItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onComposeFunc,nil,getlocal("alienWeapon_compose"),25)
    self.composeItem:setScale(btnScale)
    self.composeItem:setVisible(false)
    self.composeItem:setPosition(ccp(-9999,G_VisibleSizeHeight-575))

    self.successLb = GetTTFLabel("",22)
    self.successLb:setAnchorPoint(ccp(0.5,0.5))
    self.successLb:setPosition(self.composeItem:getPositionX(),self.composeItem:getPositionY()+self.composeItem:getContentSize().height*btnScale/2+40/2)
    self.bgLayer:addChild(self.successLb,3)
    
    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:addChild(self.oneKeyItem)
    btnMenu:addChild(self.composeItem)
    btnMenu:addChild(self.perfectItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu,3)

    local function refreshListener(event,data)
        self:refreshStone(data)
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.stone.compose",refreshListener)

    return self.bgLayer
end

-- 选择两块宝石
function alienWeaponStoneDialogTab2:refreshStone(data)
        
    if self.firStoneBgSp==nil then
        do return end
    end

    if data==nil then

        self.selectStoneVo = nil

        self.firStoneBgSp:removeAllChildrenWithCleanup(true)
        self.secStoneBgSp:removeAllChildrenWithCleanup(true)
        self.getStoneBgSp:removeAllChildrenWithCleanup(true)

        self.beforeLb:setString("")
        self.afterLb:setString("")
        self.changeBg:setVisible(false)

        self.costPropSp:setVisible(false)
        self.costNumLb:setString("")
        self.costNumLb:setColor(G_ColorWhite)   

        self.successLb:setString("")

        self.perfectItem:setVisible(false)
        self.perfectItem:setPositionX(-9999)
        self.composeItem:setVisible(false)
        self.composeItem:setPositionX(-9999)

        self.oneKeyItem:setVisible(true)
        self.oneKeyItem:setPositionX(self.bgLayer:getContentSize().width/2)
    else

        self.selectStoneVo = data

        self.firStoneBgSp:removeAllChildrenWithCleanup(true)
        self.secStoneBgSp:removeAllChildrenWithCleanup(true)
        self.getStoneBgSp:removeAllChildrenWithCleanup(true)

        local function clickStoneFunc()
            eventDispatcher:dispatchEvent("alienWeapon.stone.compose")
        end

        local stoneSp1 = alienWeaponStoneVoApi:getStoneIcon(clickStoneFunc,data,true)
        stoneSp1:setPosition(getCenterPoint(self.firStoneBgSp))
        stoneSp1:setTouchPriority(-(self.layerNum-1)*20-5)
        self.firStoneBgSp:addChild(stoneSp1,1)

        local stoneSp2 = alienWeaponStoneVoApi:getStoneIcon(clickStoneFunc,data,true)
        stoneSp2:setPosition(getCenterPoint(self.secStoneBgSp))
        stoneSp2:setTouchPriority(-(self.layerNum-1)*20-5)
        self.secStoneBgSp:addChild(stoneSp2,1)

        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(data.id)

        self.changeBg:setVisible(true)

        self.beforeLb:setString(alienWeaponStoneVoApi:getStoneEffectById(self.selectStoneVo.id))
        self.afterLb:setString(alienWeaponStoneVoApi:getStoneEffectById(stoneCfg.combineget))

        local newStoneData = {id=stoneCfg.combineget,num=1}
        local newStoneCfg = alienWeaponStoneVoApi:getStoneCfgById(newStoneData.id)
        local stoneSp3 = alienWeaponStoneVoApi:getStoneIcon(function()end,newStoneData,true)
        stoneSp3:setPosition(getCenterPoint(self.getStoneBgSp))
        stoneSp3:setTouchPriority(-(self.layerNum-1)*20-5)
        self.getStoneBgSp:addChild(stoneSp3,1)

        self.costNumLb:setString("x"..FormatNumber(alienStoneCfg.main[self.selectStoneVo.id].upNum))
        -- 需要消耗的道具
        local propId = alienStoneCfg.others.upItem
        propId = string.sub(propId,8,string.len(propId))

        if bagVoApi:getItemNumId(tonumber(propId))<alienStoneCfg.main[self.selectStoneVo.id].upNum then
            self.costNumLb:setColor(G_ColorRedFlower)
        end

        self.successLb:setString(getlocal("aw_stone_compose_percent",{stoneCfg.ratio.."%%"}))

        self.perfectItem:setVisible(true)
        self.perfectItem:setPositionX(self.bgLayer:getContentSize().width/2-100)
        self.composeItem:setVisible(true)
        self.composeItem:setPositionX(self.bgLayer:getContentSize().width/2+100)
        local btnScale = 0.8

        self.costPropSp:setVisible(true)
        -- 花费道具
        self.costPropSp:setPosition(ccp(self.perfectItem:getPositionX()-5,self.perfectItem:getPositionY()+self.perfectItem:getContentSize().height*btnScale/2+40/2))
        self.costNumLb:setPosition(ccp(self.costPropSp:getPositionX(),self.costPropSp:getPositionY()))
        -- 成功率
        self.successLb:setPosition(self.composeItem:getPositionX(),self.composeItem:getPositionY()+self.composeItem:getContentSize().height*btnScale/2+40/2)

        self.oneKeyItem:setVisible(false)
        self.oneKeyItem:setPositionX(-9999)
    end
end

-- 完美合成的动画
function alienWeaponStoneDialogTab2:showComposeAction(finishCallBack)
    
    local acZhuanSp1 = CCSprite:createWithSpriteFrameName("as_ac_light_1.png")
    acZhuanSp1:setAnchorPoint(ccp(0.5,0.5))
    acZhuanSp1:setPosition(getCenterPoint(self.firStoneBgSp))
    self.firStoneBgSp:addChild(acZhuanSp1,2)

    local acZhuanSp2 = CCSprite:createWithSpriteFrameName("as_ac_light_1.png")
    acZhuanSp2:setAnchorPoint(ccp(0.5,0.5))
    acZhuanSp2:setPosition(getCenterPoint(self.secStoneBgSp))
    self.secStoneBgSp:addChild(acZhuanSp2,2)

    local spcArr=CCArray:create()
    for kk=1,8 do
        local nameStr="as_ac_light_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    acZhuanSp1:runAction(animate)

    spcArr=CCArray:create()
    for kk=1,8 do
        local nameStr="as_ac_light_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setDelayPerUnit(0.05)
    animate=CCAnimate:create(animation)

    local function runAcHandler()

        acZhuanSp1:removeFromParentAndCleanup(true)
        acZhuanSp1 = nil
        acZhuanSp2:removeFromParentAndCleanup(true)
        acZhuanSp2 = nil

        local acStarSp1 = CCSprite:createWithSpriteFrameName("as_ac_star_1.png")
        acStarSp1:setAnchorPoint(ccp(0,0.5))
        acStarSp1:setPosition(ccp(self.firStoneBgSp:getContentSize().width/2,self.firStoneBgSp:getContentSize().height/2-11))
        acStarSp1:setRotation(-55)
        self.firStoneBgSp:addChild(acStarSp1,3)

        local acStarSp2 = CCSprite:createWithSpriteFrameName("as_ac_star_1.png")
        acStarSp2:setAnchorPoint(ccp(0,0.5))
        acStarSp2:setPosition(ccp(self.secStoneBgSp:getContentSize().width/2,self.secStoneBgSp:getContentSize().height/2-11))
        acStarSp2:setRotation(-125)
        self.secStoneBgSp:addChild(acStarSp2,3)

        local spcArr1=CCArray:create()
        for kk=1,11 do
            local nameStr="as_ac_star_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr1:addObject(frame)
        end
        local animation1=CCAnimation:createWithSpriteFrames(spcArr1)
        animation1:setDelayPerUnit(0.03)
        local animate1=CCAnimate:create(animation1)
        acStarSp1:runAction(animate1)

        spcArr1=CCArray:create()
        for kk=1,11 do
            local nameStr="as_ac_star_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr1:addObject(frame)
        end
        animation1=CCAnimation:createWithSpriteFrames(spcArr1)
        animation1:setDelayPerUnit(0.03)
        animate1=CCAnimate:create(animation1)

        local function runAcHandler1()

            local acBoomSp1 = CCSprite:createWithSpriteFrameName("as_ac_perfect_1.png")
            acBoomSp1:setAnchorPoint(ccp(0.5,0.5))
            acBoomSp1:setPosition(ccp(self.getStoneBgSp:getContentSize().width/2,self.getStoneBgSp:getContentSize().height/2))
            self.getStoneBgSp:addChild(acBoomSp1,3)

            local spcArr2=CCArray:create()
            for kk=1,14 do
                local nameStr="as_ac_perfect_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                spcArr2:addObject(frame)
            end
            local animation2=CCAnimation:createWithSpriteFrames(spcArr2)
            animation2:setDelayPerUnit(0.05)
            local animate2=CCAnimate:create(animation2)
            local function runAcHandler2()

                local acCircelSp1 = CCSprite:createWithSpriteFrameName("as_ac_circle_1.png")
                acCircelSp1:setAnchorPoint(ccp(0.5,0.5))
                acCircelSp1:setPosition(ccp(self.centerBgSp:getContentSize().width/2+5,self.centerBgSp:getContentSize().height/2+15))
                self.centerBgSp:addChild(acCircelSp1,3)

                local spcArr3=CCArray:create()
                for kk=1,8 do
                    local nameStr="as_ac_circle_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    spcArr3:addObject(frame)
                end
                local animation3=CCAnimation:createWithSpriteFrames(spcArr3)
                animation3:setDelayPerUnit(0.13)
                local animate3=CCAnimate:create(animation3)
                local function runAcHandler3()
                    acCircelSp1:removeFromParentAndCleanup(true)
                    acCircelSp1 = nil

                    if finishCallBack then
                        finishCallBack()
                    end
                end
                local runAcFunc3 = CCCallFunc:create(runAcHandler3)
                local seq3 = CCSequence:createWithTwoActions(animate3,runAcFunc3)
                acCircelSp1:runAction(seq3)

                acBoomSp1:removeFromParentAndCleanup(true)
                acBoomSp1 = nil
            end
            local runAcFunc2 = CCCallFunc:create(runAcHandler2)
            local seq2 = CCSequence:createWithTwoActions(animate2,runAcFunc2)
            acBoomSp1:runAction(seq2)

            acStarSp1:removeFromParentAndCleanup(true)
            acStarSp1 = nil
            acStarSp2:removeFromParentAndCleanup(true)
            acStarSp2 = nil
        end
        local runAcFunc1 = CCCallFunc:create(runAcHandler1)
        local seq1 = CCSequence:createWithTwoActions(animate1,runAcFunc1)
        acStarSp2:runAction(seq1)
    end
    local runAcFunc = CCCallFunc:create(runAcHandler)
    local seq = CCSequence:createWithTwoActions(animate,runAcFunc)
    acZhuanSp2:runAction(seq)
end

-- 显示单个合成结果
function alienWeaponStoneDialogTab2:showComposeReward(layerNum,stoneVo)
    
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    self.rewardLayer = layer

    local function callback()
     
    end
    local sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),callback)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    sceneSp:setContentSize(rect)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum-1)*20-1)
    sceneSp:setOpacity(200)
    layer:addChild(sceneSp,1)

    local function showReward()
        local mIconBg=CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
        local mIcon=alienWeaponStoneVoApi:getStoneIcon(function()end,stoneVo,true)
        mIcon:setPosition(getCenterPoint(mIconBg))
        mIconBg:addChild(mIcon)
        if mIconBg then
            local function callback3()
                local lightSp1 = CCSprite:createWithSpriteFrameName("story_passLight1.png")
                lightSp1:setAnchorPoint(ccp(0.5,0.5))
                lightSp1:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp1,2)

                local lightSp2 = CCSprite:createWithSpriteFrameName("story_passLight2.png")
                lightSp2:setAnchorPoint(ccp(0.5,0.5))
                lightSp2:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp2,3)

                local particleS = CCParticleSystemQuad:create("public/optimize/story_pass.plist")
                particleS:setScale(1.5)
                particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                layer:addChild(particleS,4)

                local rotate = CCRotateBy:create(3,360)
                local repeatForever1 = CCRepeatForever:create(rotate)
                local reverseBy1 = rotate:reverse()
                local repeatForever2 = CCRepeatForever:create(reverseBy1)

                lightSp1:runAction(repeatForever1)
                lightSp2:runAction(repeatForever2)
                
                local descBg = CCSprite:createWithSpriteFrameName("optimize_panel2TitleBg.png")
                descBg:setPosition(ccp(320,G_VisibleSizeHeight/2+300))
                layer:addChild(descBg,6)

                local titleFontSize,titleFontColor = 23,ccc3(182,247,255)
                local lb=GetTTFLabelWrap(getlocal("aw_stone_compose_get_new"),titleFontSize,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                lb:setAnchorPoint(ccp(0.5,0.5))
                lb:setColor(titleFontColor)
                descBg:addChild(lb)
                lb:setPosition(ccp(descBg:getContentSize().width/2,descBg:getContentSize().height/2+1))
                
                local getContentBg = CCSprite:createWithSpriteFrameName("optimize_blackAlphaBar.png")
                getContentBg:setPosition(ccp(320,G_VisibleSizeHeight/2-100))
                layer:addChild(getContentBg,7)

                local getFontSize,getFontColor = 20,ccc3(140,221,255)
                local getContentLb=GetTTFLabel(alienWeaponStoneVoApi:getStoneNameStr(stoneVo.id),getFontSize)
                getContentLb:setPosition(getCenterPoint(getContentBg))
                getContentLb:setColor(getFontColor)
                getContentBg:addChild(getContentLb)

                local theMenu = CCMenu:create()
                local function stayChapter()
                    self:removeRewardLayer()
                end
                local leftItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",stayChapter,nil,getlocal("confirm"),25,nil,8)
                leftItem:setScale(0.85)
                theMenu:addChild(leftItem)

                theMenu:alignItemsHorizontallyWithPadding(50)
                theMenu:setTouchPriority(-(layerNum)*20-2)
                theMenu:setAnchorPoint(ccp(1,0.5))
                theMenu:setPosition(ccp(320,G_VisibleSizeHeight/2-200))
                layer:addChild(theMenu,8)
            end
            mIconBg:setScale(0)
            mIconBg:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIconBg,5)
            local ccScaleTo = CCScaleTo:create(0.15,1.2)
            local ccScaleTo1 = CCScaleTo:create(0.15,1.6)
            local ccScaleTo2 = CCScaleTo:create(0.15,1.2)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIconBg:runAction(seq)
        end
    end

    local callFunc=CCCallFunc:create(showReward)
    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function alienWeaponStoneDialogTab2:removeRewardLayer()
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function alienWeaponStoneDialogTab2:dispose()

    eventDispatcher:removeEventListener("alienWeapon.stone.compose",self.refreshListener)
    
    self.selectStoneVo = nil -- 选中的宝石数据

    self.firStoneBgSp = nil -- 合成消耗的第一块宝石bg精灵
    self.secStoneBgSp = nil -- 合成消耗的第二块宝石bg精灵
    self.getStoneBgSp = nil -- 合成成功后获得的宝石bg精灵

    self.beforeLb = nil -- 合成之前的属性
    self.afterLb = nil -- 合成之后的属性

    self.rewardLayer = nil -- 显示奖励的layer

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.layerNum = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneActionImage1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneActionImage1.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneActionImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneActionImage2.pvr.ccz")
end


