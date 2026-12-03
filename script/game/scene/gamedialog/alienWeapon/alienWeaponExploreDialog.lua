alienWeaponExploreDialog=commonDialog:new() -- 异星武器 神秘探索界面

function alienWeaponExploreDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.seaBgSp = nil
    nc.exploreNumLb = nil

    spriteController:addPlist("public/alienWeapon/alienWeaponImage2.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage2.pvr.ccz")

    -- 区域战海岛资源
    spriteController:addPlist("public/localWar/localWarCityIcon.plist")
    spriteController:addTexture("public/localWar/localWarCityIcon.png")

    spriteController:addPlist("serverWar/serverWarBuilding.plist")
    spriteController:addTexture("serverWar/serverWarBuilding.png")

    return nc
end

function alienWeaponExploreDialog:resetTab()
    -- 隐藏掉背景线圈
    self.panelLineBg:setVisible(false)
    -- 初始化海图
    self:initMap()
    -- 第一次进入神秘探索
    if alienWeaponExploreVoApi:getUnlockSea()==1 and alienWeaponExploreVoApi:getSeaUnlockDiff(1)==1 then
        -- 分布式引导
        eventDispatcher:dispatchEvent("alienWeapon.guid.explore")
    end
end

function alienWeaponExploreDialog:initMap()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp=CCSprite:create("public/alienWeapon/alienWeapon_trade_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setScale(math.max((G_VisibleSizeHeight-81)/bgSp:getContentSize().height,1))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81))
    self.bgLayer:addChild(bgSp,1)

    local mapScale = 2
    local mapLineY = G_VisibleSizeHeight-81
    if G_isIphoneX() == true then
        mapLineY = mapLineY - 114
    end
    if G_VisibleSizeHeight>960 then
        mapScale = 2.2
    end
    local mapLineSp = CCSprite:createWithSpriteFrameName("explore_map_line.png")
    mapLineSp:setAnchorPoint(ccp(0.5,1))
    mapLineSp:setPosition(ccp(bgSp:getContentSize().width/2,mapLineY))
    mapLineSp:setScale(mapScale)
    self.bgLayer:addChild(mapLineSp,2)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    -- 当前探索次数
    self.exploreNumLb = GetTTFLabel(getlocal("alienWeapon_explore_num",{alienWeaponExploreVoApi:getLeftExploreNum()}),G_t11)
    self.exploreNumLb:setAnchorPoint(ccp(0,0.5))
    self.exploreNumLb:setPosition(ccp(15,G_VisibleSizeHeight-130))
    self.bgLayer:addChild(self.exploreNumLb,3)

    -- 说明按钮
    local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_explore_info_6"),getlocal("alienWeapon_explore_info_5",{alienWeaponSecretSeaCfg.freeNum}),getlocal("alienWeapon_explore_info_4"),getlocal("alienWeapon_explore_info_3",{(alienWeaponSecretSeaCfg.loseFight*100).."%"}),getlocal("alienWeapon_explore_info_2"),getlocal("alienWeapon_explore_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(G_VisibleSizeWidth-infoItem:getContentSize().width/2,self.exploreNumLb:getPositionY()))
    local allMenu = CCMenu:createWithItem(infoItem)
    allMenu:setPosition(ccp(0,0))
    allMenu:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(allMenu,1)
    
    -- 刷新海域
    self:refreshSea()

    local function refreshListener(event,data)
        self:refreshSea()
    end
    -- 监听刷新事件
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.explore.refresh",refreshListener)
end

-- 刷新海域
function alienWeaponExploreDialog:refreshSea()
    
    if self.seaBgSp~=nil then
        self.seaBgSp:removeFromParentAndCleanup(true)
        self.seaBgSp = nil
    end
    -- 所有海岛容器
    self.seaBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    self.seaBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.seaBgSp:setAnchorPoint(ccp(0.5,1))
    self.seaBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81))
    self.seaBgSp:setOpacity(0)
    self.bgLayer:addChild(self.seaBgSp,3)

    local offPosY = 15
    local mapScale = 2
    if G_VisibleSizeHeight>960 then
        offPosY = 191
        mapScale = 2.3
    end

    -- 解锁的最大海域
    local unlockSea = alienWeaponExploreVoApi:getUnlockSea()
    -- 岛图片配置
    local seaPic = alienWeaponSecretSeaCfg.exploreCfg.seaPic
    -- 初始化8个海岛  
    local seaPos = alienWeaponSecretSeaCfg.exploreCfg.seaPos
    for k,v in pairs(seaPos) do
        local function islandHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienWeaponExploreVoApi:getUnlockSea()<k then
                local promptStr = ""
                local needPlayerLv = alienWeaponSecretSeaCfg.unlockLevel[k] or alienWeaponSecretSeaCfg.unlockLevel[SizeOfTable(alienWeaponSecretSeaCfg.unlockLevel)]
                if playerVoApi:getPlayerLevel()<needPlayerLv then
                    promptStr = getlocal("elite_challenge_unlock_level",{needPlayerLv})
                else
                    if alienWeaponExploreVoApi:getUnlockSea()==(k-1) then
                        promptStr = getlocal("alienWeapon_explore_lock_by_num",{getlocal("alienWeapon_explore_sea_name_"..(k-1)),alienWeaponExploreVoApi:getNeedExploreNum(k)})
                    else
                        promptStr = getlocal("alienWeapon_explore_sea_lock_prompt",{getlocal("alienWeapon_explore_sea_name_"..(k-1))})
                    end
                end
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)   
            else
                require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponExploreSelectDiffSD"
                local td = alienWeaponExploreSelectDiffSD:new(k, self)
                local titleStr = getlocal("alienWeapon_explore_sea_name_"..k)
                local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 588, height = 740, noTouch=true}
                td:init(params)

                -- smallDialog:showAlienWeaponExploreSelectDiffDialog("PanelHeaderPopup.png",CCSizeMake(588,740),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alienWeapon_explore_sea_name_"..k),k,self)
            end
        end
        -- 选择大岛屿
        local seaSp = LuaCCSprite:createWithSpriteFrameName(seaPic[k],islandHandler)
        seaSp:setAnchorPoint(ccp(0.5,0.5))
        seaSp:setPosition(ccp(v.x,v.y+offPosY))
        seaSp:setTouchPriority(-(self.layerNum-1)*20-2)
        self.seaBgSp:addChild(seaSp,3)

        local islandScale = 160/seaSp:getContentSize().width
        seaSp:setScale(islandScale)

        if k>unlockSea then
            local graySp = GraySprite:createWithSpriteFrameName(seaPic[k])
            graySp:setAnchorPoint(ccp(0.5,0.5))
            graySp:setPosition(getCenterPoint(seaSp))
            seaSp:addChild(graySp,1)

            local lockSp = CCSprite:createWithSpriteFrameName("explore_sea_lock.png")
            lockSp:setAnchorPoint(ccp(0.5,0.5))
            lockSp:setPosition(ccp(v.x,v.y+offPosY))
            self.seaBgSp:addChild(lockSp,4)
        end

        -- 名字背景
        local nameBgSp = CCSprite:createWithSpriteFrameName("protect_time_bg_2.png")
        nameBgSp:setAnchorPoint(ccp(0.5,0.5))
        nameBgSp:setPosition(ccp(seaSp:getPositionX(),seaSp:getPositionY()-seaSp:getContentSize().height*islandScale/2-15))
        self.seaBgSp:addChild(nameBgSp,3)

        local fontSize = 20
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="cn" then
            fontSize = 18
        end
        if G_isIOS()==false then
            fontSize = fontSize - 2
        end
        local nameLb = GetTTFLabelWrap(k.."."..getlocal("alienWeapon_explore_sea_name_"..k),fontSize,CCSizeMake(nameBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0.5,0.5))
        nameLb:setPosition(getCenterPoint(nameBgSp))
        nameBgSp:addChild(nameLb,1)
    end
end

function alienWeaponExploreDialog:dispose()

    -- 移除事件
    eventDispatcher:removeEventListener("alienWeapon.explore.refresh",self.refreshListener)

    self.seaBgSp = nil
    self.exploreNumLb = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeapon_trade_bg.jpg")

    spriteController:removePlist("public/alienWeapon/alienWeaponImage2.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage2.pvr.ccz")

    spriteController:removePlist("public/localWar/localWarCityIcon.plist")
    spriteController:removeTexture("public/localWar/localWarCityIcon.png")

    spriteController:removePlist("serverWar/serverWarBuilding.plist")
    spriteController:removeTexture("serverWar/serverWarBuilding.png")
end
