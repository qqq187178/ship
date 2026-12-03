-- 夺海奇兵 查看对手
killRaceMarryInfoDialog=commonDialog:new()

function killRaceMarryInfoDialog:new(isShowBtn,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.isShowBtn = isShowBtn
    nc.parent = parent
    return nc
end

--用户处理特殊需求,没有可以不写此方法
function killRaceMarryInfoDialog:doUserHandler()

    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
    
    if self.panelLineBg then
        local topDiffY = 95
        local contentHeight = 800
        if G_VisibleSizeHeight<1136 then
            topDiffY = 85
            contentHeight = 710
        end 
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,contentHeight))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-topDiffY))
    end
    self:initMainDialog()
end

-- 初始化主页
function killRaceMarryInfoDialog:initMainDialog()

    local mainBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    mainBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height))
    mainBg:setAnchorPoint(ccp(0.5,1))
    mainBg:setPosition(ccp(self.panelLineBg:getPositionX(),self.panelLineBg:getPositionY()))
    mainBg:setOpacity(0)
    self.bgLayer:addChild(mainBg,2)

    local mainBgWidth = mainBg:getContentSize().width
    local mainBgHeight = mainBg:getContentSize().height

    -- 玩家基础信息
    local marryInfo = killRaceVoApi:getMarryInfo()
    if marryInfo then

        local topDiffY = 20
        if G_VisibleSizeHeight<1136 then
            topDiffY = 5
        end

        local headPicName = marryInfo.pic
        local photoBoxAdd = marryInfo.picBoxAdd
        -- local photoBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
        local photoBg = playerVoApi:getPlayerPhotoSpGroup(headPicName,photoBoxAdd,"player_photoBg.png",nil,nil,"playerPhoto_defaultBox.png")
        photoBg:setAnchorPoint(ccp(0.5,0.5))
        photoBg:setPosition(15+photoBg:getContentSize().width/2,mainBgHeight-topDiffY-photoBg:getContentSize().height/2)
        photoBg:setOpacity(0)
        mainBg:addChild(photoBg)

        -- local photoBg1 = CCSprite:createWithSpriteFrameName("playerPhoto_defaultBox.png")
        -- photoBg1:setAnchorPoint(ccp(0.5,0.5))
        -- photoBg1:setPosition(ccp(photoBg:getContentSize().width/2,photoBg:getContentSize().height/2))
        -- photoBg:addChild(photoBg1)

        
        -- local iconSp=playerVoApi:getPlayerPhotoSpById(headPicName)--新版人物头像
        -- iconSp:setAnchorPoint(ccp(0.5,0.5))
        -- iconSp:setPosition(ccp(photoBg1:getContentSize().width/2,photoBg1:getContentSize().height/2))
        -- iconSp:setScale((photoBg1:getContentSize().height-32)/iconSp:getContentSize().height)
        -- photoBg1:addChild(iconSp,1)

        
        -- if photoBoxAdd then
        --     local posTb = {ccp(iconSp:getPositionX(),iconSp:getPositionY()),ccp(iconSp:getPositionX()-75,iconSp:getPositionY()+75)}
        --     local photoBoxSp = playerVoApi:createPhotoOthers(photoBoxAdd,posTb,photoBg1:getContentSize().width-14,2,photoBg1)
        --     if photoBoxSp then
        --         photoBg1:setOpacity(0)
        --     end
        -- end

        local fontSize = 25
        if G_isLongLanguage()==true then
            fontSize = 16
        end

        local nameLb = GetTTFLabelWrap(marryInfo.name.." "..G_LV()..marryInfo.level,G_t5,CCSizeMake(mainBgWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(ccp(photoBg:getPositionX()+photoBg:getContentSize().width/2+15,photoBg:getPositionY()+photoBg:getContentSize().height/2-5))
        mainBg:addChild(nameLb,1)

        -- 段位
        local gradeLb = GetTTFLabelWrap(getlocal("killRace_now_grade").."："..killRaceVoApi:getGradeName(marryInfo.grade,marryInfo.queue),G_t5,CCSizeMake(mainBgWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        gradeLb:setAnchorPoint(ccp(0,1))
        gradeLb:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-15))
        mainBg:addChild(gradeLb,1)

        -- 战斗力
        local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{FormatNumber(marryInfo.fight)}),G_t5,CCSizeMake(mainBgWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        powerLb:setAnchorPoint(ccp(0,1))
        powerLb:setPosition(ccp(nameLb:getPositionX(),gradeLb:getPositionY()-gradeLb:getContentSize().height-15))
        mainBg:addChild(powerLb,1)

        -- 击杀率
        local killRateLb = GetTTFLabelWrap(getlocal("killRace_rank_kill_per").."："..(marryInfo.killRate/10).."%",G_t5,CCSizeMake(mainBgWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        killRateLb:setAnchorPoint(ccp(0,1))
        killRateLb:setPosition(ccp(nameLb:getPositionX(),powerLb:getPositionY()-powerLb:getContentSize().height-15))
        mainBg:addChild(killRateLb,1)

        -- 介绍信息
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
            local str1 = getlocal("killRace_marry_info_1")
            local str2 = getlocal("killRace_marry_info_2")
            local str3 = getlocal("killRace_marry_info_3")
            local str4 = getlocal("killRace_marry_info_4")
            local str5 = getlocal("killRace_marry_info_5")
            local tabStr = {" ",str5,str4,str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
        infoItem:setPosition(ccp(mainBgWidth-65,photoBg:getPositionY()+photoBg:getContentSize().height/2-infoItem:getContentSize().height/2))

        -- 显示克制关系介绍
        local function showKeZhiHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            killRaceVoApi:showMarryKeZhiSmallDialog(self.layerNum+1)
        end
        local kezhiItem = GetButtonItem("killRace_marry_kezhi_btn.png","killRace_marry_kezhi_btn_down.png","killRace_marry_kezhi_btn_down.png",showKeZhiHandler,11)
        kezhiItem:setPosition(ccp(mainBgWidth-65,photoBg:getPositionY()-photoBg:getContentSize().height/2+kezhiItem:getContentSize().height/2))

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local tvBg =CCSprite:create("public/player/player_tvBg.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        tvBg:setAnchorPoint(ccp(0.5,1))
        local tvBgScaleY = 1
        if G_VisibleSizeHeight<1136 then
            tvBgScaleY = 0.9
        end
        tvBg:setScaleY(tvBgScaleY)
        tvBg:setPosition(ccp(mainBgWidth/2,photoBg:getPositionY()-photoBg:getContentSize().height/2-topDiffY))
        mainBg:addChild(tvBg)

        -- 天气
        local weatherLb = GetTTFLabelWrap(getlocal("killRace_marry_weather",{getlocal("killRace_marry_weather_"..killRaceVoApi:getMarryWeather())}),G_t11,CCSizeMake(tvBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        weatherLb:setAnchorPoint(ccp(0.5,0.5))
        weatherLb:setPosition(ccp(tvBg:getContentSize().width*1/4,tvBg:getContentSize().height-23))
        weatherLb:setScaleY(1/tvBgScaleY)
        tvBg:addChild(weatherLb,1)
        -- 环境
        local oceanLb = GetTTFLabelWrap(getlocal("killRace_marry_ocean",{getlocal("killRace_marry_ocean_"..killRaceVoApi:getMarryOcean())}),G_t11,CCSizeMake(tvBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        oceanLb:setAnchorPoint(ccp(0.5,0.5))
        oceanLb:setPosition(ccp(tvBg:getContentSize().width*3/4,tvBg:getContentSize().height-23))
        oceanLb:setScaleY(1/tvBgScaleY)
        tvBg:addChild(oceanLb,1)

        -- 部队
        if marryInfo.troop then

            local troopInfo
            -- 排列舰队
            for i=0,1,1 do
                for j=0,2,1 do
                    local index=((j+1)+(i*3))
                    local shipPosX = tvBg:getContentSize().width/2+2
                    local shipPosY = tvBg:getContentSize().height - 65
                    -- 舰队背景
                    local tankBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("killRace_troop_cell_bg.png",CCRect(42, 42, 5, 5),function()end)
                    tankBgSp:setContentSize(CCSizeMake((tvBg:getContentSize().width-20)/2,140))
                    tankBgSp:setAnchorPoint(ccp(0,1))
                    local tankScale = 1
                    -- tankBgSp:setScale(tankScale)
                    tankBgSp:setPosition(ccp(shipPosX-(tankBgSp:getContentSize().width*tankScale+4)*i,shipPosY-tankBgSp:getContentSize().height*tankScale*j-20*j))
                    tvBg:addChild(tankBgSp,1)
                    -- -- 数字标记
                    local numberSp = CCSprite:createWithSpriteFrameName("troops_pos_"..index..".png")
                    numberSp:setAnchorPoint(ccp(1,0))
                    numberSp:setPosition(ccp(tankBgSp:getContentSize().width-8,8))
                    tankBgSp:addChild(numberSp,1)
                    -- 该玩家护航舰队数据
                    troopInfo = marryInfo.troop[index]
                    if troopInfo==nil then
                        -- 没有tank的时候显示标记
                        local signSp=CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                        signSp:setAnchorPoint(ccp(0.5,0.5))
                        signSp:setPosition(ccp(tankBgSp:getContentSize().width/2,tankBgSp:getContentSize().height/2-15))
                        tankBgSp:addChild(signSp,1)
                    else

                        local shipId = RemoveFirstChar(troopInfo) 
                        shipId = tonumber(shipId)

                        local shipIconSp=CCSprite:createWithSpriteFrameName(tankCfg[shipId].icon)
                        local shipIconScale = 0.6
                        shipIconSp:setScale(shipIconScale)
                        shipIconSp:setAnchorPoint(ccp(0,0.5))
                        shipIconSp:setPosition(ccp(tankBgSp:getPositionX()+10,tankBgSp:getPositionY()-tankBgSp:getContentSize().height*tankScale/2))
                        tvBg:addChild(shipIconSp,1)
                        
                        local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipId].name),G_t5,CCSizeMake(tankBgSp:getContentSize().width*tankScale-shipIconSp:getContentSize().width*shipIconScale-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        soldiersLbName:setAnchorPoint(ccp(0,1))
                        soldiersLbName:setPosition(ccp(shipIconSp:getPositionX()+shipIconSp:getContentSize().width*shipIconScale+5,shipIconSp:getPositionY()+shipIconSp:getContentSize().width*shipIconScale/2))
                        tvBg:addChild(soldiersLbName,1)
                        
                        local soldiersLbNum = GetTTFLabel(killRaceCfg.troopsNum,G_t5)
                        soldiersLbNum:setAnchorPoint(ccp(0,0))
                        soldiersLbNum:setPosition(ccp(soldiersLbName:getPositionX(),shipIconSp:getPositionY()-shipIconSp:getContentSize().width*shipIconScale/2+5))
                        tvBg:addChild(soldiersLbNum,1)
                    end
                end
            end
        end

        -- 是否花费钻石重置匹配
        local costGems = nil
        -- 已经重置的次数
        local hasResetNum = killRaceVoApi:getDayResetMarry()
        if hasResetNum>=killRaceCfg.matchRule[2] then -- 如果大于免费次数，则计算花费
            -- 减去免费的次数
            hasResetNum = hasResetNum-killRaceCfg.matchRule[2]+1
            costGems = killRaceCfg.matchRule[3] + (hasResetNum-1)*killRaceCfg.matchRule[4]
            if costGems>killRaceCfg.matchRule[5] then -- 价格上限
                costGems = killRaceCfg.matchRule[5]
            end
        end

        local btnDiffY = -130
        if G_VisibleSizeHeight<1136 then
            btnDiffY = -90
        end
        -- 更换对手
        local function rechangeMarryHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if killRaceVoApi:getSeasonStatus()~=1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage2108"),28)
                do return end
            end
            local function changeMarryHandler()
                local function marryCallBack()
                    local parent = self.parent
                    self.parent = nil
                    self:close2()
                    local function showMarryInfo()
                        killRaceVoApi:showMarryInfoDialog(self.layerNum+1,nil,parent)
                    end
                    killRaceVoApi:showMarrySmallDialog(self.layerNum+1,showMarryInfo)
                end
                killRaceVoApi:requestMarry(marryCallBack,costGems)
            end
            if costGems~=nil and costGems>0 then
                local function onConfirm()
                    if(costGems>playerVoApi:getGems())then
                        GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems)
                        do return end
                    else
                        changeMarryHandler()
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("killRace_marry_change_cost",{costGems}),nil,self.layerNum+1)
            else
                changeMarryHandler()
            end
        end
        local rechangeItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rechangeMarryHandler,nil,getlocal("killRace_marry_change"),G_t8)
        rechangeItem:setPosition(ccp(G_VisibleSizeWidth*1/4,btnDiffY))

        -- 钻石icon
        local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setScale(40/goldIcon:getContentSize().width)
        goldIcon:setAnchorPoint(ccp(1,0))
        goldIcon:setPosition(ccp(G_VisibleSizeWidth*1/4-10,btnDiffY+rechangeItem:getContentSize().height/2+2))
        mainBg:addChild(goldIcon)
        
        local goldStr = getlocal("daily_lotto_tip_2")
        if costGems~=nil then
            goldStr = costGems
        end
        -- 花费数量
        local goldLb = GetTTFLabel(goldStr,G_t11)
        goldLb:setAnchorPoint(ccp(0,0))
        goldLb:setPosition(ccp(G_VisibleSizeWidth*1/4-8,btnDiffY+rechangeItem:getContentSize().height/2+5))
        mainBg:addChild(goldLb)

        -- 部署
        local function attackHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            killRaceVoApi:showTroopDialog(self.layerNum+1,self)
        end
        local attackItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",attackHandler,nil,getlocal("sham_fightTitle"),G_t8)
        attackItem:setPosition(ccp(G_VisibleSizeWidth*3/4-35,btnDiffY))

        local menu = CCMenu:createWithItem(infoItem)
        menu:addChild(kezhiItem)
        if self.isShowBtn==nil then
            menu:addChild(rechangeItem)
            menu:addChild(attackItem)
        else
            goldIcon:setVisible(false)
            goldLb:setVisible(false)
        end
        menu:setPosition(ccp(0,0))
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        mainBg:addChild(menu)

    end
end

function killRaceMarryInfoDialog:close()
    if self.isShowBtn==nil then
        local function onConfirm( ... )
            self:close2()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("killRace_marry_save_prompt"),nil,self.layerNum+1)
    else
        self:close2()
    end
end


function killRaceMarryInfoDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.isShowBtn = nil
    if self.parent and self.parent.backToMainDialogHandler then
        self.parent:backToMainDialogHandler()
        self.parent = nil
    end
    self = nil
end



