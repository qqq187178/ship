--公海领地入口
aDMainDialog=commonDialog:new()

function aDMainDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.showEffectTips = nil
    self.upBg = nil
    self.attBg = nil -- 属性背景
    self.attTb = nil
    self.btnBg = nil
    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    G_ap("public/allianceDomain/allianceDomainImage2")
    G_ap("public/allianceDomain/allianceDomainMiniMap")
    return nc
end


function aDMainDialog:resetTab()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.upBg=CCSprite:create("public/allianceWar2/allianceWar2Map.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.upBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(self.upBg)
    self.upBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 80))

    self.btnBg = CCSprite:createWithSpriteFrameName("adBottomBg.png")
    if self.btnBg==nil then
        self.btnBg = CCSprite:createWithSpriteFrameName("BlackBg.png")
    end
    self.btnBg:setAnchorPoint(ccp(0.5,0))
    self.btnBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(self.btnBg)

    local attBgY = self.btnBg:getPositionY() + self.btnBg:getContentSize().height

    self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("adCommonBg.png",CCRect(318, 2, 2, 1),function()end)
    self.attBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,200))
    self.attBg:setAnchorPoint(ccp(0.5,0))
    self.attBg:setPosition(ccp(G_VisibleSizeWidth/2,attBgY))
    self.bgLayer:addChild(self.attBg)

    local upBgY = attBgY + self.attBg:getContentSize().height
    local tabTb = {getlocal("allianceDomain_main_add"),getlocal("allianceDomain_main_buff"),getlocal("allianceDomain_main_cost")}
    local tabBtn=CCMenu:create()
    local tabHeight=upBgY + 22
    local fontSize = 26
    if G_isLongLanguage()==true then
        fontSize = 20
    end
    local tabIndex=0
    local tabBtnItem
    for k,v in pairs(tabTb) do
        local picName,picNameDown = "aD_btn2.png","aD_btn2Down.png"
        tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        local function tabClick(idx)
            return self:tabClick(idx)
        end
        tabBtnItem:registerScriptTapHandler(tabClick)

        local lb=GetTTFLabelWrap(v,fontSize,CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        tabBtnItem:addChild(lb,1)
        lb:setTag(31)
        if k~=1 then
          lb:setColor(ccc3(112,148,163))
        else
          lb:setColor(ccc3(183,247,255))
        end

        self.allTabs[k]=tabBtnItem
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(tabIndex)

        if tabIndex==0 then
            tabBtnItem:setPosition(G_VisibleSizeWidth/2-tabBtnItem:getContentSize().width,tabHeight)
        elseif tabIndex==1 then
            tabBtnItem:setPosition(G_VisibleSizeWidth/2,tabHeight)
        elseif tabIndex==2 then
            tabBtnItem:setPosition(G_VisibleSizeWidth/2+tabBtnItem:getContentSize().width,tabHeight)
        end

        if tabIndex==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        tabIndex=tabIndex+1
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(G_VisibleSizeWidth/2,upBgY + 40))
    self.bgLayer:addChild(line)

    self:updateShow()
end

function aDMainDialog:tabClick(idx)
    self.oldSelectedTabIndex=self.selectedTabIndex
    for k,v in pairs(self.allTabs) do
        local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        if v:getTag()==idx then
            v:setEnabled(false)
            tabBtnLabel:setColor(ccc3(183,247,255))
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
            tabBtnLabel:setColor(ccc3(112,148,163))
        end
    end
    self:updateShow()
end

function aDMainDialog:updateShow()
    if self.attTb then
        for k,v in pairs(self.attTb) do
            v:removeFromParentAndCleanup(true)
            v = nil
        end
        self.attTb = nil
    end
    self.attTb = {}
    local fontSize,fontColor = 20,ccc3(101,227,254)
    local posX = 20
    local posY = self.attBg:getContentSize().height - 50
    if self.selectedTabIndex == 0 then
        if(G_getCurChoseLanguage()=="nl")then
            fontSize = 18
        end
        local addValue = allianceDomainVoApi:getAllAddValue()
        local singW = (G_VisibleSizeWidth - 40)/3
        for i=1,SizeOfTable(addValue) do
            local valueData = addValue[i]
            local name,pic = allianceDomainVoApi:getAddValueInfo(valueData[1])
            local nameLb = GetTTFLabel(getlocal(name)..":",fontSize)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setColor(fontColor)
            nameLb:setPosition(posX,posY)
            self.attBg:addChild(nameLb)
            table.insert(self.attTb,nameLb)
            
            local valueLb = GetTTFLabel("+"..(string.format("%.2f",valueData[2] * 100)).."%",fontSize)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(posX + nameLb:getContentSize().width,posY)
            self.attBg:addChild(valueLb)
            table.insert(self.attTb,valueLb)
            if i % 3 == 0 then
                posX = 20
                posY = posY - 60
            else
                posX = posX + singW
            end
        end
    elseif self.selectedTabIndex == 1 then
        posY = self.attBg:getContentSize().height - 20
        local range = allianceDomainVoApi:getAreaRange()
        local att,speed = allianceDomainVoApi:getBuffValue()
        local buffLabel = GetTTFLabelWrap(getlocal("allianceDomain_main_buff_area"),fontSize,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        buffLabel:setAnchorPoint(ccp(0,0.5))
        buffLabel:setPosition(posX,posY - buffLabel:getContentSize().height/2)
        self.attBg:addChild(buffLabel)

        local buffLabel2 = GetTTFLabel(getlocal("allianceDomain_main_buff_area"),fontSize)
        local valueX = posX + buffLabel2:getContentSize().width
        if valueX > G_VisibleSizeWidth - 100 then
            valueX = G_VisibleSizeWidth - 100
        end

        local buffValueLabel = GetTTFLabel("("..range.."*"..range..")",fontSize)
        buffValueLabel:setAnchorPoint(ccp(0,0.5))
        buffValueLabel:setPosition(valueX,posY - buffLabel:getContentSize().height/2)
        self.attBg:addChild(buffValueLabel)
        buffValueLabel:setColor(G_ColorBlue)
        table.insert(self.attTb,buffLabel)
        table.insert(self.attTb,buffValueLabel)
        
        posY = posY - buffLabel:getContentSize().height - 20

        local buffAttLabel = GetTTFLabelWrap(getlocal("allianceDomain_main_buff_attack",{(att*100).."%%"}),fontSize,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        buffAttLabel:setAnchorPoint(ccp(0,0.5))
        buffAttLabel:setPosition(posX,posY - buffAttLabel:getContentSize().height/2)
        self.attBg:addChild(buffAttLabel)

        -- local buffAttLabel2 = GetTTFLabel(getlocal("allianceDomain_main_buff_attack",{(att*100).."%%"}),fontSize)
        -- valueX = posX + buffAttLabel2:getContentSize().width
        -- if valueX > G_VisibleSizeWidth - 100 then
        --     valueX = G_VisibleSizeWidth - 100
        -- end

        -- local buffAttValueLabel = GetTTFLabel(,fontSize)
        -- buffAttValueLabel:setAnchorPoint(ccp(0,0.5))
        -- buffAttValueLabel:setPosition(valueX,posY - buffAttLabel:getContentSize().height/2)
        -- self.attBg:addChild(buffAttValueLabel)
        -- buffAttValueLabel:setColor(G_ColorBlue)
        table.insert(self.attTb,buffAttLabel)
        -- table.insert(self.attTb,buffAttValueLabel)

        posY = posY - buffAttLabel:getContentSize().height - 20
        local buffSpeedLabel = GetTTFLabelWrap(getlocal("allianceDomain_main_buff_speed",{(speed*100).."%%"}),fontSize,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        buffSpeedLabel:setAnchorPoint(ccp(0,0.5))
        buffSpeedLabel:setPosition(posX,posY - buffSpeedLabel:getContentSize().height/2)
        self.attBg:addChild(buffSpeedLabel)

        -- local buffSpeedLabel2 = GetTTFLabel(getlocal("allianceDomain_main_buff_speed",{(att*100).."%%"}),fontSize)
        -- valueX = posX + buffSpeedLabel2:getContentSize().width
        -- if valueX > G_VisibleSizeWidth - 100 then
        --     valueX = G_VisibleSizeWidth - 100
        -- end

        -- local buffSpeedValueLabel = GetTTFLabel(,fontSize)
        -- buffSpeedValueLabel:setAnchorPoint(ccp(0,0.5))
        -- buffSpeedValueLabel:setPosition(valueX,posY - buffSpeedLabel:getContentSize().height/2)
        -- self.attBg:addChild(buffSpeedValueLabel)
        -- buffSpeedValueLabel:setColor(G_ColorBlue)
        table.insert(self.attTb,buffSpeedLabel)
        -- table.insert(self.attTb,buffSpeedValueLabel)
    elseif self.selectedTabIndex == 2 then
        posY = self.attBg:getContentSize().height - 20
        local tipLb = GetTTFLabelWrap(getlocal("allianceDomain_main_costTip"),fontSize,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tipLb:setAnchorPoint(ccp(0,0.5))
        tipLb:setPosition(posX,posY - tipLb:getContentSize().height/2)
        self.attBg:addChild(tipLb)
        table.insert(self.attTb,tipLb)

        posY = posY - tipLb:getContentSize().height - 40

        local costTb = allianceDomainVoApi:getCostEveryDay()
        local singW = (G_VisibleSizeWidth - 40)/2
        local nowEnergy = costTb[1][3] -- 当前控制台内能量
        local needEnergy = costTb[1][2] -- 维持今日发展值消耗
        local showStrTb = {nowEnergy,needEnergy}
        for i=1,2 do

            local nameLb=GetTTFLabel(getlocal("allianceDomain_main_cost_desc_"..i)..":",fontSize)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(posX,posY))
            nameLb:setColor(fontColor)
            self.attBg:addChild(nameLb)
            table.insert(self.attTb,nameLb)

            local numLb=GetTTFLabel(FormatNumber(showStrTb[i]),fontSize)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(ccp(posX + nameLb:getContentSize().width,posY))
            self.attBg:addChild(numLb)
            table.insert(self.attTb,numLb)

            posY = posY - 45
        end
    end
end

--设置对话框里的tableView
function aDMainDialog:initTableView()
    local areaX,areaY = allianceDomainVoApi:getAreaPos()
    local areaStatus = allianceDomainVoApi:getAreaStatus()
    local fontSize = 20

    local areaTb = {}
    local posX
    local posY
    

    if G_isIphoneX() == true then
        if areaX and areaY then
            posY=G_VisibleSizeHeight - 350
        else
            posY=G_VisibleSizeHeight - 430
        end
    elseif G_isIphone5()==true then
        if areaX and areaY then
            posY=G_VisibleSizeHeight - 300
        else
            posY=G_VisibleSizeHeight - 380
        end
    else
        if areaX and areaY then
            posY=G_VisibleSizeHeight - 160
        else
            posY=G_VisibleSizeHeight - 320
        end
    end
    
    local zTb = {{4,4,"b4",2},{6,6,"b6",1},{5,5,"b5",3},
                 {8,6,"b7",5},{1,1,"b1",4},{7,6,"b8",6},
                 {2,3,"b3",8},{9,6,"b9",7},{3,2,"b2",9},
                }

    local function showFunc(param1,param2,tag)
        -- 海域状态异常不可点击
        if allianceDomainVoApi:getAreaStatus()~=1 then
           -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_area_status_error"),28)
            do return end
        end
        local bid = "b"..tag
        local buildVo = allianceDomainVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.level > 0 then
            if bid=="b1" then -- 中心基地
                allianceDomainVoApi:showTaskDialog(bid,self.layerNum+1)
            elseif bid=="b2" then-- 仓库
                allianceDomainVoApi:showBagDialog(bid,self.layerNum+1)
            elseif bid=="b3" then-- 控制台
                allianceDomainVoApi:showControlDialog(bid,self.layerNum+1)
            elseif bid=="b4" then -- 铀矿
                allianceDomainVoApi:showCollectDialog(bid,self.layerNum+1)
            elseif bid=="b5" then -- 天然气
                allianceDomainVoApi:showCollectDialog(bid,self.layerNum+1)
            else
                if base.allianceDomainWar~=1 or allianceDomainVoApi:getBuildingStatus(bid)~=2 then
                    do return end
                end
                allianceDomainVoApi:ShowBuildDetailSmallDialog(self.layerNum+1,bid,nil,true)
            end
        else
            if base.allianceDomainWar~=1 or allianceDomainVoApi:getBuildingStatus(bid)~=1 then
                do return end
            end
            if areaX and areaY then
                local function gotoDomain()
                    G_closeAllCommonDialog()
                    allianceDomainVoApi:createHandler(areaX,areaY)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoDomain,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_goto_domain"),nil,self.layerNum+1)
            end
        end
    end

    for i=1,9 do
        local areaSp = LuaCCSprite:createWithSpriteFrameName("ad_build_floor_"..zTb[i][1]..".png",showFunc)
        areaSp:setAnchorPoint(ccp(0.5,0.5))
        areaSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(areaSp,i)
        if i % 3 == 0 then
            areaSp:setFlipX(true)
        end

        if posX == nil then
            posX = G_VisibleSizeWidth/2 - areaSp:getContentSize().width
            posY = posY - areaSp:getContentSize().height/2
        end
        areaSp:setPosition(posX,posY)

        local btype = zTb[i][2]
        local bid = zTb[i][3]

        areaSp:setTag(tonumber(RemoveFirstChar(bid)))

        local buildVo = allianceDomainVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.level > 0 then
            local moveX,moveY = allianceDomainVoApi:getAllianceBuildPosDiff(bid)
            if btype ~= 6 or base.allianceDomainWar==1 then
                local pic = allianceDomainVoApi:getBuildingIconByTypeAndLv(btype)
                local buildSp = CCSprite:createWithSpriteFrameName(pic)
                buildSp:setAnchorPoint(ccp(0.5,0.5))
                buildSp:setPosition(areaSp:getContentSize().width/2+moveX,areaSp:getContentSize().height/2+moveY)
                areaSp:addChild(buildSp,10+i)
            end
        else
            local adBuildStatus = allianceDomainVoApi:getBuildingStatus(bid)
            local moveX,moveY = allianceDomainVoApi:getAllianceBuildPosDiff(bid,status)
            if adBuildStatus==2 then -- 可升级
            elseif adBuildStatus==1 then -- 可建造
                local pic = allianceDomainVoApi:getBuildingIconByTypeAndLv(btype)
                local buildSp = CCSprite:createWithSpriteFrameName(pic)
                buildSp:setPosition(areaSp:getContentSize().width/2+moveX,areaSp:getContentSize().height/2+moveY)
                areaSp:addChild(buildSp,10+i)
                buildSp:setColor(ccc3(255,255,255))
                buildSp:setOpacity(130)
            elseif tonumber(btype)<6 then -- 锁定或未开放
                local diffX = 0
                local diffY = 0
                if bid=="b1" then
                    diffX = -16
                    diffY = -7
                elseif bid=="b2" then
                    diffX = 0
                    diffY = 6
                elseif bid=="b3" then
                    diffX = 0
                    diffY = -3
                elseif bid=="b5" then
                    diffX = -5
                    diffY = 0
                end
                local lockIcon = CCSprite:createWithSpriteFrameName("ad_build_lock.png")
                lockIcon:setPosition(areaSp:getContentSize().width/2+moveX+diffX,areaSp:getContentSize().height/2+moveY-20+diffY)
                lockIcon:setScale(0.8)
                areaSp:addChild(lockIcon,10+i)
            end
        end
        
        if i % 3 == 0 then
            posX = G_VisibleSizeWidth/2 - areaSp:getContentSize().width
            posY = posY - areaSp:getContentSize().height
        else
            posX = posX + areaSp:getContentSize().width
        end
    end

    
    if areaX and areaY then
        posY = posY + 40
        local posStr=areaX..","..areaY
        local posLb = GetTTFLabel(getlocal("allianceDomain_main_pos",{posStr}),fontSize)
        posLb:setAnchorPoint(ccp(0.5,0.5))
        posLb:setPosition(G_VisibleSizeWidth/2,posY)
        self.bgLayer:addChild(posLb)

        posY = posY - 35
        
        local currentValue = allianceDomainVoApi:getDevelopValue()
        local maxValue = allianceDomainVoApi:getMaxDevelop()
        local developStr = getlocal("scheduleChapter",{currentValue,maxValue})
        local developLb = GetTTFLabel(getlocal("allianceDomain_developValue")..":"..developStr,fontSize)
        developLb:setAnchorPoint(ccp(0.5,0.5))
        developLb:setPosition(G_VisibleSizeWidth/2,posY)
        self.bgLayer:addChild(developLb)


        if areaStatus==1 and currentValue < maxValue then
            local addItem
            local function addCallBack()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if allianceDomainVoApi:checkIsLeader()==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_allot_prompt"),30)
                    do return end
                end
                if allianceDomainVoApi:getAreaStatus() == 1 then
                    local function buyCallBack()
                        developStr = getlocal("scheduleChapter",{allianceDomainVoApi:getDevelopValue(),allianceDomainVoApi:getMaxDevelop()})
                        if developLb then
                            developLb:setString(getlocal("allianceDomain_developValue")..":"..developStr)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_buyDevelopSuccess"),30)
                        if addItem then
                            addItem:setVisible(false)
                            addItem:setEnabled(false)
                        end
                        self:updateShow()
                    end
                    allianceDomainVoApi:showBuyDevelopSDialog(self.layerNum+1,buyCallBack)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_buyCanNotTip"),30)
                end
            end
            addItem=GetButtonItem("acc_more_btn.png","acc_more_btn.png","acc_more_btn.png",addCallBack)
            local addBtn=CCMenu:createWithItem(addItem)
            addBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            addBtn:setPosition(ccp(G_VisibleSizeWidth/2 + developLb:getContentSize().width/2 + 50,posY))
            self.bgLayer:addChild(addBtn)
        end

        local function showInfo()
            local infoSize=22
            if G_isLongLanguage()==true or G_getCurChoseLanguage()=="thai" then
                infoSize=18
            end
            PlayEffect(audioCfg.mouseClick)
            local tabStr={"\n",
            getlocal("allianceDomain_main_info8",{allianceDomainVoApi:getTimeStr(allianceCity.mainTime[1][1],allianceCity.mainTime[1][2]),allianceDomainVoApi:getTimeStr(allianceCity.mainTime[2][1],allianceCity.mainTime[2][2])}),"\n",
            getlocal("allianceDomain_main_info7"),"\n",
            getlocal("allianceDomain_main_info6",{allianceCity.cityDown}),"\n",
            getlocal("allianceDomain_main_info5",{allianceCity.cityStopValue}),"\n",
            getlocal("allianceDomain_main_info4"),"\n",
            getlocal("allianceDomain_main_info3"),"\n",
            getlocal("allianceDomain_main_info2"),"\n",
            getlocal("allianceDomain_main_info1"),"\n",
            "\n"}
            local tabColor={}--{nil,G_ColorYellowPro,nil}
            local td=smallDialog:new()
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,tabColor,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1) 
        end
        local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
        infoItem:setScale(0.9)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(G_VisibleSizeWidth - 60,G_VisibleSizeHeight-130))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(infoBtn)


        if areaStatus == 1 then
            local rebelY = self.attBg:getPositionY() + self.attBg:getContentSize().height + 120
            --捕获海盗按钮
            local function onClickRebel()
                PlayEffect(audioCfg.mouseClick)
                allianceDomainVoApi:showRebelDialog(self.layerNum+1)
            end
            local rebelItem=GetButtonItem("aD_rebelBtn.png","aD_rebelBtnDown.png","aD_rebelBtnDown.png",onClickRebel,2,nil,25)
            local rebelBtn=CCMenu:createWithItem(rebelItem)
            rebelBtn:setPosition(ccp(G_VisibleSizeWidth - 60,rebelY))
            rebelBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            self.bgLayer:addChild(rebelBtn)
        end
    else
        local tvY=G_VisibleSizeHeight - 300
        local tvH = 200
        self.showEffectTips = {}
        for i=1,6 do
            local tipStr = ""
            if i == 2 then
                tipStr = getlocal("allianceDomain_main_tip"..i,{allianceCity.allianceLevel})
            elseif i == 3 then
                tipStr = getlocal("allianceDomain_main_tip"..i,{allianceCity.mineLimit})
            elseif i == 4 then
                tipStr = getlocal("allianceDomain_main_tip"..i,{allianceCity.mineLimit})
            else
                tipStr = getlocal("allianceDomain_main_tip"..i)
            end

            local effectLabel=GetTTFLabelWrap(tipStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            effectLabel:setAnchorPoint(ccp(0,0))
            self.showEffectTips[i] = {effectLabel:getContentSize().height,effectLabel}
        end

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvH),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setPosition(ccp(0,tvY))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(120)
    end
end


function aDMainDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.showEffectTips)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.showEffectTips[idx+1][1] + 10)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local effectLabel = self.showEffectTips[idx+1][2]
    effectLabel:setPosition(20,10)
    cell:addChild(effectLabel)
    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function aDMainDialog:doUserHandler()
    local btnY = self.btnBg:getPositionY() + self.btnBg:getContentSize().height/2
    local fontSize = 25
    local areaPosx,areaPosy = allianceDomainVoApi:getAreaPos()
    local areaStatus = allianceDomainVoApi:getAreaStatus()
    local buildStr
    local buildBtn=CCMenu:create()
    if areaPosx and areaPosy and areaStatus == 1 then
        if allianceDomainVoApi:checkIsLeader() == true then
            local function onClickMove()
                PlayEffect(audioCfg.mouseClick)
                if allianceDomainVoApi:checkDomainWarStartAndSignUp()==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_move_prompt"),30)
                    do return end
                end
                -- 显示领地搬家的消耗面板
                allianceDomainVoApi:showCreateDomainDialog(self.layerNum+1)
            end
            local moveItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickMove,2,getlocal("allianceDomain_main_move"),25)
            buildBtn:addChild(moveItem)
        end
        buildStr = getlocal("allianceDomain_main_goto")
    elseif allianceDomainVoApi:checkIsLeader() == true then
        if areaStatus==nil then
            buildStr = getlocal("allianceDomain_main_build")
        elseif areaStatus == 0 then
            buildStr = getlocal("allianceDomain_main_recovery")
        end
    end

    if buildStr then
        local function onClickBuild()
            PlayEffect(audioCfg.mouseClick)
            if areaPosx and areaPosy then
                G_closeAllCommonDialog()
                allianceDomainVoApi:createHandler(areaPosx,areaPosy)
            else
                local alliance=allianceVoApi:getSelfAlliance()
                if alliance and alliance.name and string.find(alliance.name,"@")~=nil then
                    local function changeName()
                        require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
                        mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("alliance_changeName"),getlocal("alliance_changeContent",{getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name")}),2)
                    end

                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceDomain_changeAllianceName"),nil,self.layerNum+1,nil,changeName,nil,true)
                    do return end
                end

                local areaStatus = allianceDomainVoApi:getAreaStatus()
                if areaStatus==nil then
                     -- 显示申请领地的消耗面板
                    allianceDomainVoApi:showCreateDomainDialog(self.layerNum+1)
                elseif areaStatus==0 then
                    -- 合服之后
                    if allianceDomainVoApi:checkDevelopEnough()==true then
                        self:close()
                        G_closeAllCommonDialog()
                        allianceDomainVoApi:createHandler()
                    else
                        allianceDomainVoApi:showRecoveyCostDialog(self.layerNum+1)
                    end
                end
            end
        end
        local buildItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickBuild,2,buildStr,25)
        buildBtn:addChild(buildItem)
    end

    buildBtn:alignItemsHorizontallyWithPadding(60)
    buildBtn:setPosition(ccp(G_VisibleSizeWidth/2,btnY))
    buildBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(buildBtn)
end

function aDMainDialog:tick()
    
end

function aDMainDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2Map.jpg")
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/allianceDomain/allianceDomainMiniMap")

    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    if self.attTb then
        for k,v in pairs(self.attTb) do
            v:removeFromParentAndCleanup(true)
            v = nil
        end
        self.attTb = nil
    end
    self.layerNum=nil
    self.showEffectTips = nil
    self.upBg = nil
    self.attBg = nil -- 属性背景
    self.btnBg = nil
end




