-- 夺海奇兵  排兵布阵界面
killRaceTroopDialog=commonDialog:new()

function killRaceTroopDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType = 40
    nc.fightLb = nil -- 当前选择部队的战斗力
    nc.parent = parent
    return nc
end

--用户处理特殊需求,没有可以不写此方法
function killRaceTroopDialog:doUserHandler()

    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))

    local btnPosY = G_VisibleSizeHeight<1136 and 65 or 150

    if btnPosY==150 and G_getCurChoseLanguage()=="ru" then
        btnPosY = 65
    end

    -- 查看对手
    local function lookHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        killRaceVoApi:showMarryInfoDialog(self.layerNum+1,false)
    end
    local lookItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lookHandler,nil,getlocal("killRace_troop_look_marry"),25)
    lookItem:setPosition(ccp(G_VisibleSizeWidth*1/5,btnPosY))

    -- 阵型
    local function formationHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function readCallback(tank,hero)
        end
        killRaceVoApi:showTroopFormationSmallDialog(self.layerNum+1,readCallback,self.bgLayer)
    end
    local formationItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",formationHandler,nil,getlocal("formation"),25)
    formationItem:setPosition(ccp(G_VisibleSizeWidth/2,btnPosY))

    -- 攻击
    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local fleetInfo = tankVoApi:getTanksTbByType(self.troopType)
        local fleetNum = 0 -- 上阵舰队数，必须六个位置都上，1200艘船
        for k,v in pairs(fleetInfo) do
            if v and v[2] and v[2]==killRaceCfg.troopsNum then
                fleetNum = fleetNum + 1
            end
        end
        if fleetNum==6 then
            local function requestCallBack()
                if self.parent and self.parent.close2 then
                    self.parent:close2()
                end
                self:close()
            end
            killRaceVoApi:requestBattle(requestCallBack,fleetInfo)
        else
            -- 有空位，则提示
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_attack_not_enough"),30)
        end
    end
    local attackItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",attackHandler,nil,getlocal("tankAtk"),25)
    attackItem:setPosition(ccp(G_VisibleSizeWidth*4/5,btnPosY))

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
        local str1 = getlocal("killRace_troop_set_info_1")
        local str2 = getlocal("killRace_troop_set_info_2")
        local str3 = getlocal("killRace_troop_set_info_3",{killRaceCfg.troopsNum})
        local str4 = getlocal("killRace_troop_set_info_4")
        local str5 = getlocal("killRace_troop_set_info_5")
        local tabStr = {" ",str5,str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
    infoItem:setPosition(ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-140))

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
    kezhiItem:setPosition(ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-230))

    local menu = CCMenu:createWithItem(lookItem)
    menu:addChild(formationItem)
    menu:addChild(attackItem)
    menu:addChild(infoItem)
    menu:addChild(kezhiItem)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(menu)

    local fontSize = 26
    if G_isLongLanguage()==true then
        fontSize = 20
    end

    local posY = G_VisibleSizeHeight-140

    self.fightLb = GetTTFLabelWrap(getlocal("killRace_troop_now_fight",{FormatNumber(killRaceVoApi:getTroopFight(self.troopType))}),fontSize,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.fightLb:setAnchorPoint(ccp(0,0.5))
    self.fightLb:setPosition(ccp(50,infoItem:getPositionY()))
    self.fightLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.fightLb,1)

    local fontWidth = G_VisibleSizeWidth-200
    -- 天气
    local weatherLb,weatherHeight = G_getRichTextLabel(killRaceVoApi:getWeatherStr(killRaceVoApi:getMarryWeather()),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
    -- 克制
    local oceanLb,oceanHeight = G_getRichTextLabel(getlocal("killRace_marrr_ocean_effect_"..killRaceVoApi:getMarryOcean()),nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
    
    weatherLb:setAnchorPoint(ccp(0,1))
    weatherLb:setPosition(ccp(50,self.fightLb:getPositionY()-self.fightLb:getContentSize().height/2-15))
    self.bgLayer:addChild(weatherLb,1)

    oceanLb:setAnchorPoint(ccp(0,1))
    oceanLb:setPosition(ccp(50,weatherLb:getPositionY()-weatherHeight-25))
    self.bgLayer:addChild(oceanLb,1)

    local function selectCallBack()
        self:refreshtroopFight()
    end
    -- 显示编辑部队
	require "luascript/script/game/scene/gamedialog/killRace/killRaceEditTroopsLayer"
    local editLayer = killRaceEditTroopsLayer:new()
    local diffY = 60
    if G_getCurChoseLanguage()~="cn" or G_VisibleSizeHeight<1136 then
        diffY = 10
    end
    editLayer:initLayer(self.troopType,self.bgLayer,self.layerNum,oceanLb:getPositionY()-oceanHeight-diffY,selectCallBack)
    -- 存储当前布阵layer
    killRaceVoApi:setEditTroopDialog(editLayer)

    if self.panelLineBg then
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-268-(G_VisibleSizeHeight<1136 and 0 or 176)))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90))
    end

    local keZhiLb = GetTTFLabelWrap(getlocal("killRace_troop_prompt"),fontSize,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    keZhiLb:setAnchorPoint(ccp(0.5,0.5))
    keZhiLb:setPosition(ccp(G_VisibleSizeWidth/2,attackItem:getPositionY()+attackItem:getContentSize().height/2+keZhiLb:getContentSize().height/2+(G_VisibleSizeHeight<1136 and 25 or 50)))
    self.bgLayer:addChild(keZhiLb,1)
end

-- 刷新当前选择的部队战斗力
function killRaceTroopDialog:refreshtroopFight()
    if self.fightLb and self.fightLb.setString then
        self.fightLb:setString(getlocal("killRace_troop_now_fight",{FormatNumber(killRaceVoApi:getTroopFight(self.troopType))}))
    end
end

function killRaceTroopDialog:initTableView()

end

-- 窗口show的动画结束
function killRaceTroopDialog:showCompleted()
    -- 隐藏下层面板，提高渲染效率
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
        if v and v.setDisplay and v~=self then
            v:setDisplay(false) --隐藏所有commonDialog面板
        end
    end
end

function killRaceTroopDialog:dispose()

    tankVoApi:clearTanksTbByType(self.troopType)
    killRaceVoApi:setEditTroopDialog(nil)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer= nil
    end

    for k,v in pairs(base.commonDialogOpened_WeakTb) do
        if v and v.setDisplay then
            v:setDisplay(true) --显示原有的所有smallDialog面板
        end
    end

    self.troopType = nil
    self.fightLb = nil -- 当前选择部队的战斗力
    self.parent = nil -- 爸爸
    self = nil
end