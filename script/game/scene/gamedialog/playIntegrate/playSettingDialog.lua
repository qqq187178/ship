--玩法整合设置小面板
playSettingDialog=newSmallDialog:new()

function playSettingDialog:new(systemType,typeCfg,info)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.systemType = systemType
    self.typeCfg = typeCfg
    self.info = info
    self.listTb={}--下拉框所选
    self.listViewTb = {}--下拉框ui
    self.viewHspace=50--listView 上下空隙
    require "luascript/script/game/scene/gamedialog/CCListView"
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    return nc
end

function playSettingDialog:initContent()
    local titleBg=CCSprite:createWithSpriteFrameName("playIntegrate_line2.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight-50))
    self.bgLayer:addChild(titleBg)

    local bkg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5, G_getPy(titleBg)-G_getH(titleBg)-2), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, self.dialogHeight-95-90), {anchorCcp=ccp(0.5,1), childNum=0})

    local titleLb = GetTTFLabel(getlocal(self.typeCfg.title),G_getLS(20, 18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb)

    local tipLb = GetTTFLabel(getlocal("playIntegrate_costGemTip"),G_t15)
    if tipLb:getContentSize().width > self.dialogWidth - 20 then
        tipLb = GetTTFLabelWrap(getlocal("playIntegrate_costGemTip"),G_t15,CCSize(self.dialogWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    end
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setPosition(ccp(self.dialogWidth*0.5,110))
    self.bgLayer:addChild(tipLb)
    tipLb:setVisible(false)
    
    local setValueTab = {0,0}--最多2个
    local selectRepairType
    self.listTb = {0,0,0}--最多3个
    if self.systemType == "alliance" then
        setValueTab = {0,0,0,0,0}
        self.listTb = {1,1,1,1,1,1}
    end

    local dataKey="play"..self.systemType.."@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    -- print("~~~~~~~~~~dataValue: ", dataValue, dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            for i=1,SizeOfTable(valueArr) do
                setValueTab[i] = tonumber(valueArr[i])
            end
        end

        if dataArr[2] ~= "" then
            selectRepairType = tonumber(dataArr[2])
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            for i=1,SizeOfTable(valueArr) do
                self.listTb[i] = tonumber(valueArr[i])
            end
        end
    end
    self.setValueTab = setValueTab

    local checkX = G_getLS(100,40)
    local checkLineH = 60
    local checkY = titleBg:getPositionY() - titleBg:getContentSize().height - checkLineH*0.5
    local checkIconTb = {}
    local itemSize = 60

    if self.systemType == "alienTower" then --异能塔扫荡的一个提示信息
        local alienTowerDesc = GetTTFLabel(getlocal("play_alienTower_desc"),G_t5)
        if alienTowerDesc:getContentSize().width > self.dialogWidth - 40 then
            alienTowerDesc = GetTTFLabelWrap(getlocal("play_alienTower_desc"),G_t5,CCSize(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        end
        alienTowerDesc:setAnchorPoint(ccp(0.5,0.5))
        alienTowerDesc:setPosition(ccp(self.bgLayer:getContentSize().width / 2,checkY))
        self.bgLayer:addChild(alienTowerDesc)

        checkY = checkY - checkLineH
    elseif self.systemType == "alliance" then
        
        -- 资源捐献描述
        local topDesc = G_addWrapLb(self.bgLayer, ccp(57, self.dialogHeight-207), getlocal("playIntegrate_raid_chooseRes"), G_getLS(20,16), 450, {anchorCcp=ccp(0,0.5), lbType="left", lbTypeV="center", childNum=1})
        checkY = topDesc:getPositionY() - G_getH(topDesc)/2 - 40
        checkX = 167

        self.botDesc = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 140), "", G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1, fColor=G_weakWarningColor})
    end


    local function updateTipShow()
        local hasSelected = false
        if self.systemType == "alliance" then
            -- 预计捐献次数
            local dNum = 0
            for kk = 2, #self.listTb, 1 do
                if self.listTb[kk] and self.listTb[kk] > 0 and self.setValueTab[kk-1] == 1 then
                    dNum = dNum + self.listTb[kk]
                end
            end
            self.botDesc:setString(getlocal("playIntegrate_raid_donate", {dNum}))
        end
        if self.systemType ~= "expedition" and self.systemType ~= "alliance" then
            for i=1,self.typeCfg.setting do
                if setValueTab[i] and setValueTab[i] == 1 then
                    hasSelected = true
                    break
                end
            end
            if self.systemType == "challenge" or self.systemType == "elite" or self.systemType == "explore" or self.systemType == "medal" then
                if selectRepairType and selectRepairType == 2 then
                    hasSelected = true
                end
            end
            if self.systemType=="arena" then
                local idTb3={}
                local dataTb3={}
                local maxNum=1
                hasSelected=not tipLb:isVisible()
                if hasSelected and arenaVoApi then
                    maxNum=arenaVoApi:getMaxBuyNum()+1
                end
                for i=1,maxNum do
                    idTb3[i]=hasSelected and 1 or nil
                    dataTb3[i]=getlocal("challenge_raid",{i*5})
                end
                if hasSelected==false then
                    idTb3[1]=1
                end
                self.listViewTb[1]:setData(dataTb3, idTb3)
                self.listViewTb[1]:setDefLb(getlocal("challenge_raid",{5}))
            end
        end
        tipLb:setVisible(hasSelected)
    end
    local hasSelected = false--至少选中一个
    for i=1,self.typeCfg.setting do
        if setValueTab[i] == nil then
            setValueTab[i] = 0
            self.setValueTab[i] = 0
        end
        local function checkClick(hd,fn,idx)
            if setValueTab[idx] == 0 then
                setValueTab[idx] = 1
                self.setValueTab[idx] = 1
                checkIconTb[idx]:setVisible(true)
            else
                setValueTab[idx] = 0
                self.setValueTab[idx] = 0
                checkIconTb[idx]:setVisible(false)                
            end
            updateTipShow()
        end
        local checkBg = LuaCCSprite:createWithSpriteFrameName("newUI_checkBg_1.png",checkClick)
        checkBg:setAnchorPoint(ccp(0.5,0.5))
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        checkBg:setPosition(ccp(checkX,checkY))
        self.bgLayer:addChild(checkBg, 2)
        checkBg:setTag(i)

        local checkIcon = CCSprite:createWithSpriteFrameName("newUI_checkFlag_1.png")
        checkIcon:setAnchorPoint(ccp(0.5,0.5))
        checkIcon:setPosition(ccp(checkX,checkY))
        self.bgLayer:addChild(checkIcon, 3)
        if setValueTab[i] == 0 then
            checkIcon:setVisible(false)
        else
            hasSelected = true
        end
        checkIconTb[i]=checkIcon

        local LbW = self.dialogWidth - checkX - 40
        local checkLabel = GetTTFLabel(getlocal("play_"..self.systemType.."_"..i),G_t5)
        if checkLabel:getContentSize().width > LbW then
            checkLabel = GetTTFLabelWrap(getlocal("play_"..self.systemType.."_"..i),G_t5,CCSize(LbW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        end
        checkLabel:setAnchorPoint(ccp(0,0.5))
        checkLabel:setPosition(ccp(checkX+20,checkY))
        self.bgLayer:addChild(checkLabel, 3)

        if self.systemType == "alliance" then
            checkLabel:setAnchorPoint(ccp(0.5,0.5))
            checkLabel:setPositionX(260)
            G_addSp(self.bgLayer, ccp(G_getPx(checkLabel), G_getPy(checkLabel)), "playIntegrate_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        checkY = checkY - checkLineH
    end

    
    
    if self.systemType == "challenge" or self.systemType == "elite" or self.systemType == "explore" or self.systemType == "medal" then
    elseif self.systemType == "alliance" then
        hasSelected = false
    elseif self.systemType == "expedition" then
        local tipLb = GetTTFLabelWrap(getlocal("play_expedition_settingTip"),G_t12,CCSize(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        tipLb:setAnchorPoint(ccp(0,0))
        tipLb:setPosition(20,120)
        self.bgLayer:addChild(tipLb)
        hasSelected = false
    end
    tipLb:setVisible(hasSelected)
    
    checkX = checkX+G_getLS(100,120)
    local isOpen=false
    local addY
    if self.systemType=="arena" then--军事演习
        addY = 180
        isOpen=self:add_jsyx(addY,checkX,hasSelected)
    elseif self.systemType=="accessory" then--补给线
        addY = 180
        isOpen=self:add_bjx(addY,checkX)
    elseif self.systemType=="challenge" then--副本扫荡
        addY = 230
        isOpen=self:add_fb(addY,checkX)
    elseif self.systemType== "elite" then--剧情战役
        addY = 180
        isOpen=self:add_jqzy(addY,checkX)
    elseif self.systemType=="explore" then--装备探索
        addY = 180
        isOpen=self:add_zbts(addY,checkX)
    elseif self.systemType=="medal" then--徽章副本
        addY = 180
        isOpen=self:add_hzxt(addY,checkX)
    elseif self.systemType=="alienTower" then--异能塔扫荡
        addY = 180
        isOpen=self:add_ynt(addY,checkX)
    elseif self.systemType=="awExplore" then -- 神秘海域探索扫荡
        addY = 180
        isOpen=self:add_hyts(addY,checkX)
    elseif self.systemType=="alliance" then -- 军团科技捐献
        isOpen=self:add_alliance(self.dialogHeight-145)
    end
    if addY then
        local lineSp = CCSprite:createWithSpriteFrameName("playIntegrate_line1.png")
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(self.dialogWidth/2,addY+30)
        lineSp:setScaleX((self.dialogWidth-20)/lineSp:getContentSize().width)
        self.bgLayer:addChild(lineSp, 1)

        tipLb:setPositionY(lineSp:getPositionY() + (checkY +  checkLineH*0.5 - lineSp:getPositionY())*0.5 - tipLb:getContentSize().height*0.5)
    end
    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local value1,value2,value3 = "","",""
        for i=1,self.typeCfg.setting do
            if value1 == "" then
                value1 = setValueTab[i]
            else
                value1 = value1..","..setValueTab[i]
            end
        end
        if selectRepairType then
            value2 = value2..selectRepairType
        end

        if self.listTb and SizeOfTable(self.listTb) > 0 then
            for i=1,SizeOfTable(self.listTb) do
                if value3 == "" then
                    value3 = self.listTb[i]
                else
                    value3 = value3..","..self.listTb[i]
                end
            end
        end

        local dataValueNew = value1.."_"..value2.."_"..value3
        if dataValue ~= dataValueNew then
            -- print("~~~~~~~~~save dataValue: ", dataValueNew)
            local dataKey="play"..self.systemType.."@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,dataValueNew)
            CCUserDefault:sharedUserDefault():flush()
            
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("collect_border_save"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth/2,50))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(sureMenu)
end

--军事演习
function playSettingDialog:add_jsyx(startY,listX, hasSelected)
    
    local descY = startY
    local descLb3 = GetTTFLabelWrap(getlocal("play_raid_num"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb3:setAnchorPoint(ccp(0.5,0.5))
    descLb3:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb3)
    local idTb3={}
    local dataTb3={}
    local maxNum=1
    if arenaVoApi then
        maxNum=arenaVoApi:getMaxBuyNum()+1
    end
    for i=1,maxNum do
        idTb3[i]=hasSelected and 1 or nil
        dataTb3[i]=getlocal("challenge_raid",{i*5})
    end
    if hasSelected==false then
        idTb3[1]=1
    end
    local function callFun3(selectIdx)
        self.listTb[1]=selectIdx
    end
    local listView3=CCListView:new()
    local lvSp3=listView3:create(nil,dataTb3,callFun3,self.layerNum,self.listTb[1] == 0 and 1 or self.listTb[1],idTb3,290)
    self.bgLayer:addChild(lvSp3)
    local listBkg = tolua.cast(lvSp3:getChildByTag(10),"CCSprite")
    lvSp3:setPosition(listX,descY - listBkg:getContentSize().height*0.5)
    
    listView3:setNotTips(getlocal("ac_sd_arena"))
    self.listViewTb = {listView3}
    return true
end

--补给线
function playSettingDialog:add_bjx(startY,listX)
    if playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv then
        return false
    end

    local idTb={}
    local dataTb={}
    local len=SizeOfTable(accessoryVoApi:getECCfg())
    local minIndex,maxIndex
    for ii=1,len do
        local cstNum=accessoryVoApi:canAttack(ii)
        if cstNum==4 then
            table.insert(idTb,-1)
        else
            if self.info.echallenge and self.info.echallenge.echallenge and self.info.echallenge.echallenge.info and self.info.echallenge.echallenge.info[ii] and self.info.echallenge.echallenge.info[ii]==3 then
                table.insert(idTb,ii)
                if minIndex == nil then
                    minIndex = ii
                end
                if maxIndex == nil or maxIndex < ii then
                    maxIndex = ii
                end
            else
                table.insert(idTb,-1)
            end
        end
        table.insert(dataTb,getlocal("task_tab3_bjx_lab5",{ii}))
    end
    
    if minIndex == nil then
        minIndex = 1
    end

    if maxIndex == nil then
        maxIndex = 1
    end
    -- print("cache.....startNum...",self.listTb[1],"endNum.....",self.listTb[2])

    local descY = startY--190
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_start"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local function callFun1(selectIdx)
        self.listTb[1]=idTb[selectIdx]
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1] == 0 and minIndex or self.listTb[1],idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    
    descY = descY - self.viewHspace
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_end"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)
    
    local function callFun2(selectIdx)
        self.listTb[2]=idTb[selectIdx]
    end
    local listView2=CCListView:new()
    local lvSp2=listView2:create(nil,dataTb,callFun2,self.layerNum,self.listTb[2] == 0 and maxIndex or self.listTb[2],idTb)
    self.bgLayer:addChild(lvSp2)
    local listBkg = tolua.cast(lvSp2:getChildByTag(10),"CCSprite")
    lvSp2:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    self.listViewTb = {listView,listView2}
    return true
end

--副本
function playSettingDialog:add_fb(startY,listX)
    local cpInfo=checkPointVoApi:getUnlockCheckPointVo()
    local idTb={}
    local dataTb={}
    local idTb2={}
    local dataTb2={}

    local function getData2(zNum)
        idTb2={}
        dataTb2={}
        local gcfg=self.info.challenge
        local zHasNum=checkPointVoApi:getChapterNum()
        local sgcNum=(zNum-1)*zHasNum+1
        local egcNum=zNum*zHasNum
        for i=sgcNum,egcNum do
            local ix=i-sgcNum+1
            print(zNum,ix,sgcNum,egcNum,gcfg[i])
            if gcfg[i] and gcfg[i]==3 then
                table.insert(idTb2,ix)
            else
                table.insert(idTb2,-1)
            end
            table.insert(dataTb2,getlocal("task_tab3_bjx_lab5",{ix}))
        end
    end

    for k1,v1 in pairs(cpInfo) do
        if v1.isUnlock then
            table.insert(idTb,k1)
            table.insert(dataTb,getlocal("task_tab3_fb_lab4",{k1}))
        end
    end

    getData2(self.listTb[1])

    -- print("cache.....zNum...",self.listTb[1],"gNum.....",self.listTb[2])
    
    local descY = startY--220
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_chapter"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local listView2=CCListView:new()
    local function callFun1(selectIdx)
        self.listTb[1]=idTb[selectIdx]
        getData2(self.listTb[1])
        listView2:setData(dataTb2,idTb2)
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1] == 0 and 1 or self.listTb[1] ,idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)
    
    
    descY = descY - self.viewHspace
    local descLb2 = GetTTFLabelWrap(getlocal("play_raid_checkPoint"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5,0.5))
    descLb2:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb2)
    local function callFun2(selectIdx)
        self.listTb[2]=idTb2[selectIdx]
    end
    local lvSp2=listView2:create(nil,dataTb2,callFun2,self.layerNum,self.listTb[2] == 0 and 1 or self.listTb[2],idTb2)
    self.bgLayer:addChild(lvSp2)
    local listBkg = tolua.cast(lvSp2:getChildByTag(10),"CCSprite")
    lvSp2:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    descY = descY - self.viewHspace
    local descLb3 = GetTTFLabelWrap(getlocal("play_raid_num"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb3:setAnchorPoint(ccp(0.5,0.5))
    descLb3:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb3)
    local idTb3={1,1,1,1}
    local dataTb3={getlocal("challenge_raid",{5}),getlocal("challenge_raid",{10}),getlocal("challenge_raid",{20}),getlocal("play_raid_all")}

    local function callFun3(selectIdx)
        self.listTb[3]=selectIdx
    end
    local listView3=CCListView:new()
    local lvSp3=listView3:create(nil,dataTb3,callFun3,self.layerNum,self.listTb[3] == 0 and 1 or self.listTb[3],idTb3,290)
    self.bgLayer:addChild(lvSp3)
    local listBkg = tolua.cast(lvSp3:getChildByTag(10),"CCSprite")
    lvSp3:setPosition(listX,descY - listBkg:getContentSize().height*0.5)
    
    self.listViewTb = {listView,listView2,listView3}
    return true
end

--剧情战役
function playSettingDialog:add_jqzy(startY,listX)
    local cpInfo=elitePointVoApi:getUnlockChapterVo()
    local idTb={}
    local dataTb={}
    local idTb2={}
    local dataTb2={}

    local function getData2(zNum)
        idTb2={}
        dataTb2={}
        local pointNum = elitePointVoApi:getPointNum()
        for i=1,pointNum do
            table.insert(dataTb2,getlocal("task_tab3_bjx_lab5",{i}))
            if cpInfo[zNum] and cpInfo[zNum].chapterTab and cpInfo[zNum].chapterTab[i] and cpInfo[zNum].chapterTab[i].starNum == 3 then
                table.insert(idTb2,i)
            else
                table.insert(idTb2,-1)
            end
        end
    end

    for k1,v1 in pairs(cpInfo) do
        if v1.isUnlock then
            table.insert(idTb,k1)
            table.insert(dataTb,getlocal("task_tab3_fb_lab4",{k1}))
        end
    end

    getData2(self.listTb[1]==0 and 1 or self.listTb[1])

    local listView2=CCListView:new()
    local descY = startY--220
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_chapter"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local function callFun1(selectIdx)
        self.listTb[1]=idTb[selectIdx]
        getData2(self.listTb[1])
        listView2:setData(dataTb2,idTb2)
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1]==0 and 1 or self.listTb[1],idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    descY = descY - self.viewHspace
    local descLb2 = GetTTFLabelWrap(getlocal("play_raid_checkPoint"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5,0.5))
    descLb2:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb2)
    local function callFun2(selectIdx)
        self.listTb[2]=idTb2[selectIdx]
    end
    local lvSp2=listView2:create(nil,dataTb2,callFun2,self.layerNum,self.listTb[2] == 0 and 1 or self.listTb[2],idTb2)
    self.bgLayer:addChild(lvSp2)
    local listBkg = tolua.cast(lvSp2:getChildByTag(10),"CCSprite")
    lvSp2:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    descY = descY - self.viewHspace
    self.listViewTb = {listView,listView2}
    return true
end

--装备探索
function playSettingDialog:add_zbts(startY,listX)
    local curZnum=heroEquipChallengeVoApi:getUnlockChapter()
    local maxZnum=heroEquipChallengeVoApi:getShowMaxPointNum()
    local idTb={}
    local dataTb={}
    local idTb2={}
    local dataTb2={}

    local function getData2(zNum)
        idTb2={}
        dataTb2={}
        local gcfg=self.info.challenge2
        local zHasNum=heroEquipChallengeVoApi:getChapterNum()
        local needStarNum=heroEquipChallengeVoApi:getPointMaxStarNum()
        local sgcNum=(zNum-1)*zHasNum+1
        local egcNum=zNum*zHasNum

        for i=sgcNum,egcNum do
            local ix=i-sgcNum+1
            if gcfg[i] and gcfg[i]>=needStarNum then
                table.insert(idTb2,ix)
            else
                table.insert(idTb2,-1)
            end
            table.insert(dataTb2,getlocal("task_tab3_bjx_lab5",{ix}))
        end
    end

    for i2=1,maxZnum do
        if i2<=curZnum then
            table.insert(idTb,i2)
            table.insert(dataTb,getlocal("task_tab3_fb_lab4",{i2}))
        end
    end
    getData2(self.listTb[1] == 0 and 1 or self.listTb[1])

    -- print("cache.....zNum...",self.listTb[1],"gNum.....",self.listTb[2])    
    local listView2=CCListView:new()
    
    local descY = startY --190
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_chapter"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)
    local function callFun1(selectIdx)
        -- print("zNum.....",selectIdx,idTb[selectIdx])
        self.listTb[1]=idTb[selectIdx]
        getData2(self.listTb[1])
        listView2:setData(dataTb2,idTb2)
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1] == 0 and 1 or self.listTb[1],idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    descY = descY - self.viewHspace
    local descLb2 = GetTTFLabelWrap(getlocal("play_raid_checkPoint"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5,0.5))
    descLb2:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb2)
    local function callFun2(selectIdx)
        self.listTb[2]=idTb2[selectIdx]
    end
    local lvSp2=listView2:create(nil,dataTb2,callFun2,self.layerNum,self.listTb[2] == 0 and 1 or self.listTb[2],idTb2)
    self.bgLayer:addChild(lvSp2)
    local listBkg = tolua.cast(lvSp2:getChildByTag(10),"CCSprite")
    lvSp2:setPosition(listX,descY - listBkg:getContentSize().height*0.5)
    
    self.listViewTb = {listView,listView2}
    return true
end

--徽章系统
function playSettingDialog:add_hzxt(startY,listX)
    local chapterIndex = medalVoApi:getFuBenActiveChapterIndex()
    local chapterCfg = medalVoApi:getFubenCfgByIndex(chapterIndex,0)

    local idTb = {}
    local passNum
    local maxIndex = 1--最大解锁关卡
    local needPassNum = medalVoApi:getFuBenRaidNeedPassNum()
    for i=1,SizeOfTable(chapterCfg) do
      if passNum and passNum == 0 then --上一关未通关
        idTb[i] = -1
      else
        passNum = medalVoApi:getFuBenPassNum(chapterIndex,i)
        idTb[i] = passNum
        if passNum >= needPassNum then
            maxIndex = i
        end
      end
    end
    local descY = startY --190
    local descLb1 = GetTTFLabelWrap(getlocal("play_raid_checkPoint"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local function callFun1(selectIdx)
        if idTb[selectIdx] < needPassNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_raid_notTip"),30)
            do return -1 end
        end
        self.listTb[1]=selectIdx
    end
    require "luascript/script/game/scene/gamedialog/medal/medalListView"
    local listView=medalListView:new()
    --默认选择当日开启的副本的最远一关（可扫荡）
    local listLayer=listView:create(callFun1,self.layerNum,self.listTb[1] == 0 and maxIndex or self.listTb[1],idTb,-(self.layerNum-1)*20-11)
    self.bgLayer:addChild(listLayer)
    local listBkg = tolua.cast(listLayer:getChildByTag(10),"CCSprite")
    listLayer:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    descY = descY - self.viewHspace

    local descLb2 = GetTTFLabelWrap(getlocal("play_raid_num"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5,0.5))
    descLb2:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb2)

    local idTb3={1,1,1,1}
    local dataTb3={getlocal("challenge_raid",{5}),getlocal("challenge_raid",{10}),getlocal("challenge_raid",{20}),getlocal("play_raid_all2")}

    local function callFun3(selectIdx)
        self.listTb[2]=selectIdx
    end
    local listView3=CCListView:new()
    local lvSp3=listView3:create(nil,dataTb3,callFun3,self.layerNum,self.listTb[2] == 0 and 1 or self.listTb[2],idTb3,290)
    self.bgLayer:addChild(lvSp3)
    local listBkg = tolua.cast(listLayer:getChildByTag(10),"CCSprite")
    lvSp3:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    self.listViewTb = {listView,listView3}
    return true
end

--异能塔扫荡
function playSettingDialog:add_ynt(startY,listX)
    if playerVoApi:getPlayerLevel() < alienArmsVoApi:getPermitLevel() then
        return false
    end

    local idTb={}
    local dataTb={}
    local minIndex = 1
    local maxIndex = alienArmsVoApi:getMaxRaidLayerNum()/5
    
    for ii=1,maxIndex do
        table.insert(idTb,ii)
        table.insert(dataTb,getlocal("alienTower_rush_layer",{ii * 5}))
    end

    local descY = startY
    local descLb1 = GetTTFLabelWrap(getlocal("task_tab3_bjx_lab3"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local function callFun1(selectIdx)
        self.listTb[1]=idTb[selectIdx]
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1] == 0 and minIndex or self.listTb[1],idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    
    descY = descY - self.viewHspace
    local descLb1 = GetTTFLabelWrap(getlocal("task_tab3_bjx_lab4"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)
    
    local function callFun2(selectIdx)
        self.listTb[2]=idTb[selectIdx]
    end
    local listView2=CCListView:new()

    local lvSp2=listView2:create(nil,dataTb,callFun2,self.layerNum,self.listTb[2] == 0 and maxIndex or self.listTb[2],idTb)
    self.bgLayer:addChild(lvSp2)
    local listBkg = tolua.cast(lvSp2:getChildByTag(10),"CCSprite")
    lvSp2:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    self.listViewTb = {listView,listView2}
    return true
end

--神秘海域探索扫荡
function playSettingDialog:add_hyts(startY,listX)
    if playerVoApi:getPlayerLevel() < alienWeaponSecretSeaCfg.unlockLevel[1] then
        return false
    end

    local idTb={}
    local dataTb={}
    local minIndex = 1
    local per = 5
    local maxIndex = 90 / per
    
    for i=minIndex,maxIndex do
        table.insert(idTb,i)
        table.insert(dataTb,getlocal("ac_zbbk_btnExplore",{i * per}))
    end

    local descY = startY
    local descLb1 = GetTTFLabelWrap(getlocal("playIntegrate_exploreRaidNum"),G_t5,CCSize(listX-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(listX*0.5,descY)
    self.bgLayer:addChild(descLb1)

    local function callFun1(selectIdx)
        self.listTb[1]=idTb[selectIdx]
    end
    local listView=CCListView:new()
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum,self.listTb[1] == 0 and minIndex or self.listTb[1],idTb)
    self.bgLayer:addChild(lvSp)
    local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)

    self.listViewTb = {listView}
    return true
end

--军团捐献
function playSettingDialog:add_alliance(startY)

    local descY = startY
    local descLb1 = G_addWrapLb(self.bgLayer, ccp(57, descY), getlocal("playIntegrate_raid_chooseSkill"), G_getLS(20,16), 180, {anchorCcp=ccp(0,0.5), lbType="left", lbTypeV="center", childNum=1})

    -- 当前可捐献的军团科技
    local idxTb = allianceVoApi:getCanDonateIdxTb()
    local strTb1 = {}
    local idTb1 = {}
    for k, v in pairs(idxTb) do
        local nameStr = v == 0 and getlocal("help5_t2_t1") or getlocal(allianceSkillCfg[v].name)
        if allianceSkillVoApi:getSillIsLock(v)==1 then
            nameStr = nameStr.." "..getlocal("plane2_part_locked")
        end
        table.insert(strTb1, nameStr)
        table.insert(idTb1, v)
    end

    local function callFun1(selectIdx)
        local aLv = allianceVoApi:getSelfAlliance().level
        local isLock=allianceSkillVoApi:getSillIsLock(selectIdx)==1

		if tonumber(allianceSkillCfg[selectIdx].allianceUnlockLevel)>aLv then -- 军团没到解锁等级
            G_showTipsDialog(getlocal("backstage8031"))
		elseif allianceSkillVoApi:getAllSkills()[selectIdx] and allianceSkillVoApi:getAllSkills()[selectIdx].level and allianceSkillVoApi:getAllSkills()[selectIdx].level>=allianceVoApi:getMaxLevel() then -- 达到军团最大等级
            G_showTipsDialog(getlocal("backstage8027"))
        elseif allianceSkillVoApi:getSkillLevel(selectIdx)>=allianceSkillVoApi:getSkillMaxLevel() and allianceSkillVoApi:getSkillExp(selectIdx)>=allianceSkillVoApi:getSkillMaxExp(selectIdx) then
            G_showTipsDialog(getlocal("backstage8026"))
        elseif isLock == true then
            G_showTipsDialog(getlocal("skill_lock"))
		else
			self.listTb[1]=idxTb[selectIdx]
		end
    end
    local listView1=CCListView:new()
    local lvSp1=listView1:create(nil,strTb1,callFun1,self.layerNum,self.listTb[1] == 0 and 1 or self.listTb[1],idTb1,290)
    self.bgLayer:addChild(lvSp1)
    local listBkg = tolua.cast(lvSp1:getChildByTag(10),"CCSprite")
    lvSp1:setPosition(150,startY - listBkg:getContentSize().height*0.5)

    self.listViewTb = {listView1}
    -- 五种资源
    for i = 1, 5 do
        -- 选择捐献次数的下拉框
        local resKey
        if i==1 then
            resKey="gold"
        else
            resKey="r"..(i-1)
        end
        local donateNum=allianceVoApi:getDonateCount(i)
        local donateMaxNum=allianceVoApi:getDonateMaxNum()
        local canDonateNum=0
        local needRes = 0
        local hasRes=0
            
        if playerVo[resKey] and tonumber(playerVo[resKey]) then
            hasRes=tonumber(playerVo[resKey])
        end
        for dIndex = donateNum + 1, donateMaxNum, 1 do
            needRes= needRes + playerCfg.allianceDonateResources[dIndex]
            if hasRes >= needRes then
                canDonateNum = canDonateNum + 1
            end
        end


        local idxTb = allianceVoApi:getCanDonateIdxTb()
        local strTb = {}
        local idTb = {}
        for ii = 1, donateMaxNum, 1 do
            table.insert(strTb, tostring(ii))
            
            if ii > canDonateNum then
                table.insert(idTb, -1)
            else
                table.insert(idTb, 1)
            end
        end

        local function callFun(selectIdx)
            if selectIdx > canDonateNum then
                G_showTipsDialog(getlocal("resourcelimit"))
                do return -1 end                
            end
            self.listTb[i+1]=selectIdx

            -- 预计捐献次数
            local dNum = 0
            for kk = 2, #self.listTb, 1 do
                if self.listTb[kk] and self.listTb[kk] > 0 and self.setValueTab[kk-1] == 1 then
                    dNum = dNum + self.listTb[kk]
                end
            end
            self.botDesc:setString(getlocal("playIntegrate_raid_donate", {dNum}))
        end
        local listView=CCListView:new()
        local lvSp=listView:create(nil,strTb,callFun,self.layerNum,self.listTb[i+1] == 0 and 1 or self.listTb[i+1],idTb,120)
        self.bgLayer:addChild(lvSp, 3)
        local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
        lvSp:setPosition(330,startY - 130 - (i-1)*60)
        listView:setNotTips(getlocal("resourcelimit"))

        table.insert(self.listViewTb, listView)
    end

    return true
end

function playSettingDialog:update()
    -- body
end

function playSettingDialog:dispose()
    if self.listViewTb then
        for k,v in pairs(self.listViewTb) do
            if v then
                v:dispose()
            end
        end
        self.listViewTb = nil
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneImage.pvr.ccz")
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.systemType = nil
    self.typeCfg = nil
    self.info = nil
    self.listTb = nil
    self.viewHspace = nil
    self.isTouch=nil
    self.layerNum=nil
    self = nil
end
