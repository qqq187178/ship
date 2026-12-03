seaDrillWarTab1 = commonDialog:new()

function seaDrillWarTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc    
end

function seaDrillWarTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function seaDrillWarTab1:initTableView()
    base:addNeedRefresh(self)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.plist={}
    
    local week = seaDrillWarVoApi:getCfg("openWeek")
    local curWeek = G_getFormatWeekDay(base.serverTime)
    if (seaDrillWarVoApi:getData("st") > base.serverTime) or (seaDrillWarVoApi:getData("et") < base.serverTime and week ~= curWeek) then
        self:initNotStart()
    else
        local state = seaDrillWarVoApi:getData("curState")
        if state <= 1 then
            self:initNotStart()
        elseif state == 2 then
            self:initNotStart()
            seaDrillWarVoApi:showSelectShip(self.layerNum+1)
        elseif state == 3 then
            self:initNotStart()
            seaDrillWarVoApi:showSelectSea(self.layerNum+1)
        elseif state == 7 then
            self:initStarted()
            seaDrillWarVoApi:showEnd(self.layerNum+1,self)
        else
            self:initStarted()
        end
    end

    local function refreshEventListener1(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        self:initStarted()
    end
    self.eventListener1 = refreshEventListener1
    eventDispatcher:addEventListener("seaDrillWar.startYX",refreshEventListener1)

    local function refreshEventListener2(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        local week = seaDrillWarVoApi:getCfg("openWeek")
        local curWeek = G_getFormatWeekDay(base.serverTime)
        if week ~= curWeek then
            self:initNotStart()
        else
            self:initStarted()
        end
        -- self:initNotStart()
    end
    self.eventListener2 = refreshEventListener2
    eventDispatcher:addEventListener("seaDrillWar.endYX",refreshEventListener2)
end

function seaDrillWarTab1:initNotStart()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_noStartBg.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    -- G_addSp(self.bgLayer,ccp(320,G_SH-250),"seaDrillWar_notStartBoard.png",{anchorCcp=ccp(0.5,1)})
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_notStartBoard.png",ccp(320,G_SH-250),{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-160),6,"seaDrillWar_tab1_info",{anchorCcp=ccp(0.5,0.5),paramTb={{},{seaDrillWarVoApi:getCfg("changeModeWin")},{},{seaDrillWarVoApi:getCfg("finishWinNums")},{},{}}})
    
    local openTime = seaDrillWarVoApi:getCfg("openTime")
    local timeStr = function(hour,min)
        if hour < 10 then
            hour = "0"..hour
        end
        if min < 10 then
            min = "0" ..min
        end
        return hour..":"..min
    end
    local openTimeStr = timeStr(openTime[1][1],openTime[1][2]).."~"..timeStr(openTime[2][1],openTime[2][2])
    -- G_addWrapLb(self.bgLayer,ccp(140,G_SH-350),getlocal("seaDrillWar_desc_tab1",{getlocal("week_day_"..seaDrillWarVoApi:getCfg("openWeek")),openTimeStr,seaDrillWarVoApi:getCfg("loseNumsLimit")}),G_getLS(18,16),360,{anchorCcp=ccp(0,1),fColor=ccc3(63,61,59)})
    local content = {
        getlocal("seaDrillWar_desc_tab1_1",{getlocal("week_day_"..seaDrillWarVoApi:getCfg("openWeek")),openTimeStr}),
        getlocal("seaDrillWar_desc_tab1_2"),
        getlocal("seaDrillWar_desc_tab1_3",{seaDrillWarVoApi:getCfg("loseNumsLimit")}),
    }
    G_addLabelView(self.bgLayer,self.layerNum,ccp(140,G_SH-570),CCSizeMake(340,270),content,{anchorCcp=ccp(0,0),fontsize=G_getLS(20,16),fColor=ccc3(63,61,59)})

    G_addLb(self.bgLayer,ccp(400,G_SH-570),getlocal("ac_ryml_tab1"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(63,61,59)})
    local reward = FormatItem(seaDrillWarVoApi:getCfg("showProp"),nil,true)
    for k,v in pairs(reward) do
        G_addItem(self.bgLayer,self.layerNum,ccp(200+100*k,G_SH-640),90,v,{anchorCcp=ccp(0.5,0.5),isHideInfoPanelNum=true})
    end

    local startFunc = function()
        local state = seaDrillWarVoApi:getData("curState")
        if state == 1 or state == 2 then
            seaDrillWarVoApi:showSelectShip(self.layerNum+1)
        elseif state == 3 then
            seaDrillWarVoApi:showSelectSea(self.layerNum+1)
        elseif state == 7 then
            seaDrillWarVoApi:showEnd(self.layerNum+1,self)
        end
    end
    self.startBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(400,G_SH-750),getlocal("seaDrillWar_createTeam"),"newUI_btn4.png","newUI_btn4.png",startFunc,{anchorCcp=ccp(0.5,0.5)})
    self.timeLb = G_addLb(self.bgLayer,ccp(400,G_SH-800),G_formatActiveDate(seaDrillWarVoApi:nextOpenTime() - base.serverTime),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(194,83,23)})
    if seaDrillWarVoApi:isOpen() == false then
        self.startBtn:setEnabled(false)
    else
        self.timeLb:setVisible(false)
    end
end

function seaDrillWarTab1:initStarted()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_selectBkg.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    self.shipList = seaDrillWarVoApi:getData("curShip")
    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-160),6,"seaDrillWar_tab1_info",{anchorCcp=ccp(0.5,0.5),paramTb={{},{seaDrillWarVoApi:getCfg("changeModeWin")},{},{seaDrillWarVoApi:getCfg("finishWinNums")},{},{}}})
    
    self.timeLb2 = G_addLb(self.bgLayer,ccp(320,G_SH-160),getlocal("seaDrillWar_timeLb2",{G_getCountdownTimeStr(seaDrillWarVoApi:closeTime() - base.serverTime)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(self.bgLayer,ccp(320,G_SH-210),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(626,25),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(self.bgLayer,ccp(50,G_SH-210),getlocal("rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(260,G_SH-210),getlocal("alliance_scene_button_info_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(400,G_SH-210),getlocal("serverwar_point"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(540,G_SH-210),getlocal("ac_yjxd_rank_troops"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.personRank = seaDrillWarVoApi:getData("personRank")
    local callfun = function(cell,idx,cellH)
        local data = self.personRank[idx+1]
        if not data then
            do return end
        end
        G_addScale9Sp(cell,ccp(315,55),"ac_bbw_rank_bkg4.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})

        if idx < 3 then
            G_addSp(cell,ccp(0,55),"seaDrillWar_rank"..(idx+1)..".png",{anchorCcp=ccp(0,0.5)})
        else
            G_addLb(cell,ccp(50,55),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
        end

        local head = playerVoApi:getPlayerPhotoSpGroup(data[3],{data[4],data[5]},"unionDrill_picBg.png",nil)
        head:setPosition(ccp(140,cellH/2))
        head:setAnchorPoint(ccp(0.5,0.5))
        head:setOpacity(255)
        head:setScale(0.6)
        cell:addChild(head,3)

        G_addLb(cell,ccp(260,55),data[2],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(183,247,255)})
        G_addLb(cell,ccp(400,55),data[6],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        local ckzr = function()
            seaDrillWarVoApi:showPlayerTeam(self.layerNum+1,self,data[2],string.sub(data[7].area[1],3),data[7].area[2],data[7].troops)
        end
        G_addBtn(cell,self.layerNum,ccp(540,55),"","seaDrillWar_fdj.png","seaDrillWar_fdj.png",ckzr,{anchorCcp=ccp(0.5,0.5)})
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    G_addTv(self.bgLayer,ccp(5,540),self.layerNum,CCSizeMake(630,G_SH-770),callfun,callfun2,110,5,{anchorCcp=ccp(0,0)})

    if #self.personRank == 0 then
        G_addLb(self.bgLayer,ccp(320,G_SH/2+150),getlocal("serverWarLocal_noData"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    G_addScale9Sp(self.bgLayer,ccp(320,485),"seaDrillWar_myRank.png",CCRect(0,0,0,0),CCSizeMake(626,107),{anchorCcp=ccp(0.5,0.5)})

    local head = playerVoApi:getPlayerPhotoSpGroup(playerVoApi:getPic(),{playerVoApi:getPicOther()[1],playerVoApi:getPicOther()[2]},"unionDrill_picBg.png",nil)
    head:setPosition(ccp(140,485))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    head:setScale(0.6)
    self.bgLayer:addChild(head,3)

    local myScore = seaDrillWarVoApi:getData("curScore")
    local myRank = seaDrillWarVoApi:getData("myRank")
    if myRank ~= -1 and myRank <= 3 then
        G_addSp(self.bgLayer,ccp(0,485),"seaDrillWar_rank"..myRank..".png",{anchorCcp=ccp(0,0.5)})
    else
        if myRank == -1 then
            G_addWrapLb(self.bgLayer,ccp(50,485),getlocal("backstage30816"),20,80,{anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(self.bgLayer,ccp(50,485),""..myRank,20,{anchorCcp=ccp(0.5,0.5)})
        end
    end

    G_addLb(self.bgLayer,ccp(260,485),playerVoApi:getPlayerName(),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(183,247,255)})
    G_addLb(self.bgLayer,ccp(400,485),myScore,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local reportFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:showReport(self.layerNum+1,self,sData.data.report)
            end
        end
        socketHelper:seaDrillWar_report(cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(560,485),"","seaDrillWar_reportBtn.png","seaDrillWar_reportBtn.png",reportFunc,{anchorCcp=ccp(0.5,0.5)})
    

    self.lifeNode = CCNode:create()
    self.lifeNode:setPosition(0,0)
    self.bgLayer:addChild(self.lifeNode)

    self.teamLayer = CCLayer:create()
    self.teamLayer:setPosition(0,0)
    self.bgLayer:addChild(self.teamLayer)

    self.teamNode = CCNode:create()
    self.teamNode:setPosition(0,0)
    self.teamLayer:addChild(self.teamNode)

    self:addMyTeam()

    self:addLife()

    G_addLb(self.bgLayer,ccp(460,60),getlocal("seaDrillWar_yxScore",{seaDrillWarVoApi:getData("curScore")}),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(460,30),getlocal("seaDrillWar_winTimes",{seaDrillWarVoApi:getData("curWin")}),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local ppFunc = function()
        if seaDrillWarVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("acOver"))
            local week = seaDrillWarVoApi:getCfg("openWeek")
            local curWeek = G_getFormatWeekDay(base.serverTime)
            print(week)
            print(curWeek)
            if week ~= curWeek then
                self:initNotStart()
            else
                self:initStarted()
            end
            do return end
        end
        if seaDrillWarVoApi:getData("curState") == 6 then
            if seaDrillWarVoApi:getData("eidx") == nil then
                seaDrillWarVoApi:showEvent(self.layerNum+1,self,seaDrillWarVoApi:getData("eventPool"))
            else
                local eventGroup = seaDrillWarVoApi:getData("curEvents")
                local eidx = seaDrillWarVoApi:getData("eidx")
                local events = seaDrillWarVoApi:getCfg("eventGroupList")[eventGroup].events
                local event = seaDrillWarVoApi:getCfg("eventList")[events[eidx]]
                G_dayin(event)
                if event.eventType == "ev2" then
                    seaDrillWarVoApi:showEv2(self.layerNum+1,self,event.value,eidx)
                elseif event.eventType == "ev3" then
                    seaDrillWarVoApi:showEv3(self.layerNum+1,self,seaDrillWarVoApi:getData("eventPool"),eidx,self.shipList)
                end
            end
            do return end
        end

        local troops,troopsnum = {},{}
        for k,v in pairs(self.shipList) do
            troops[k] = v[1]
            troopsnum[k] = v[2]
        end
        seaDrillWarVoApi:showMatch(self.layerNum+1,troops,troopsnum)
    end
    local ppBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(320,50),getlocal("ac_xrdz_kspp"),"newUI_btn4.png","newUI_btn4.png",ppFunc,{anchorCcp=ccp(0.5,0.5),touchNum=6,layerNum=self.layerNum})

    if seaDrillWarVoApi:getData("curState") == 7 or seaDrillWarVoApi:isOpen() == false then
        ppBtn:setVisible(false)
        G_addLb(self.bgLayer,ccp(320,50),getlocal("seaDrillWar_endTip"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    local zgFunc = function()
        seaDrillWarVoApi:showZg(self.layerNum+1,self,2)
    end
    self.lqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(50,350),"","seaDrillWar_reward.png","seaDrillWar_reward.png",zgFunc,{anchorCcp=ccp(0.5,0.5),touchNum=6,layerNum=self.layerNum})
    E_addEff1(self.lqBtn)

    local zgTimes = seaDrillWarVoApi:getData("zgTimes")
    local lqTimes = seaDrillWarVoApi:getData("lqTimes")

    self.lqBtn:setVisible(false)
    if zgTimes then
        for k,v in pairs(zgTimes) do
            if zgTimes[k] > lqTimes[k] then
                self.lqBtn:setVisible(true)
            end
        end
    end
end

function seaDrillWarTab1:addMyTeam()
    local x01 = 240
    local x12 = 370
    local x23 = 500
    local y01 = 360
    local y12 = 240
    local y23 = 120
    local getIdx = function(x,y)
        if y>y01 or y<y23 or x < x01 then
            return 0
        end
        if x < x12 and y >= y12 then
            return 1
        end
        if x >= x12 and x < x23 and y >= y12 then
            return 2
        end
        if x >= x23 and y >= y12 then
            return 3
        end
        if x < x12 and y< y12 then
            return 4
        end
        if x >= x12 and x < x23 and y < y12 then
            return 5
        end
        if x >= x23 and y < y12 then
            return 6
        end
    end

    self.initPos = 0
    self.enPos = 0

    self.shipSp = {}
    self.shipNum = {}
    local resetShip = function()
        self.teamNode:removeAllChildrenWithCleanup(true)
        G_addSp(self.teamNode,ccp(320,420),"seaDrillWar_myTeam.png",{anchorCcp=ccp(0.5,1),touchNum=5,layerNum=self.layerNum})
        local posTb = {
            ccp(305,320),
            ccp(435,320),
            ccp(565,320),
            ccp(305,210),
            ccp(435,210),
            ccp(565,210),
        }
        local power = seaDrillWarVoApi:getPower()
        self:removePic()
        for i=1,6,1 do
            local ship = self.shipList[i]
            if ship == nil then
                G_addSp(self.teamNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
                G_addSp(self.teamNode,posTb[i],"troops_num"..i..".png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
            else
                -- local item = {o={}}
                -- item.o[""..ship[1]] = ship[2]
                -- G_addItem(self.teamNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

                local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
                G_addSp(self.teamNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.65})
                local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(ship[1])))
                icon:setPosition(posTb[i])
                -- icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
                icon:setScale(0.7)
                self.teamNode:addChild(icon,2)
                self.shipSp[i] = icon
                self.plist[i] = plist
                self.shipNum[i] = G_addLb(self.teamNode,ccp(posTb[i].x+40,posTb[i].y-40),ship[2],18,{anchorCcp=ccp(1,0),childNum=3})
            end
        end
        -- G_addLb(self.teamNode,ccp(420,140),getlocal("world_war_power",{FormatNumber(power)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.teamNode,ccp(360,140),"seaDrillWar_wjPower.png",{anchorCcp=ccp(0.5,0.5)})        
        local powerStr = tostring(power)
        for i=1,#powerStr,1 do
            local numSp = "seaDrillWar_wjNum"..string.sub(powerStr,i,i)..".png"
            G_addSp(self.teamNode,ccp(365+22*i,140),numSp,{anchorCcp=ccp(0.5,0.5)})
        end

        -- G_addSp(self.teamNode,ccp(320,400),"seaDrillWar_teamTitle.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.teamNode,ccp(320,395),getlocal("seaDrillWar_myTeam"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
        local sea = tonumber(seaDrillWarVoApi:getData("curSea"))
        local curLv = seaDrillWarVoApi:getData("curSeaLv")[sea]
        local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..sea][curLv]

        G_addSp(self.teamNode,ccp(120,330),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.teamNode,ccp(120,330),"seaDrillWar_seaArea"..sea..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.teamNode,ccp(120,280),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        if curLv < #seaDrillWarVoApi:getCfg("areaList")["ar"..sea] and seaDrillWarVoApi:isOpen() then
            local lvUp = function()
                seaDrillWarVoApi:showSeaLvUp(self.layerNum+1,self)
            end
            local sjbtn = G_addBtn(self.teamNode,self.layerNum,ccp(160,282),"","seaDrillWar_lvUp.png","seaDrillWar_lvUp.png",lvUp,{anchorCcp=ccp(0.5,0.5),touchNum=6,layerNum=self.layerNum})
            local jump1 = CCMoveTo:create(0.5,ccp(sjbtn:getPositionX(),sjbtn:getPositionY()+5))
            local jump2 = CCMoveTo:create(0.1,ccp(sjbtn:getPositionX(),sjbtn:getPositionY()-5))
            local jump = CCSequence:createWithTwoActions(jump1,jump2)
            local jumpRep = CCRepeatForever:create(jump)
            sjbtn:runAction(jumpRep)
        end
        local attrCb = function()
            seaDrillWarVoApi:showAttrDetail(self.layerNum+1,ccp(320,G_SH/2))
        end

        for k,v in pairs(seaCfg.baseAttr) do
            G_addLb(self.teamNode,ccp(100,290-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.teamNode,ccp(125,290-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.teamNode,ccp(150,290-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.teamNode,ccp(100,250-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.teamNode,ccp(125,250-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.teamNode,ccp(150,250-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.teamNode,ccp(100,210-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.teamNode,ccp(125,210-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.teamNode,ccp(150,210-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end

    self.teamLayer:registerScriptTouchHandler(function (fn,x,y,touch)
        if seaDrillWarVoApi:getData("curTab") ~= 1 then
            do return end
        end
        if fn=="began" then
            self.initPos = getIdx(x,y)
            print(self.initPos)
            return 1
        elseif fn == "moved" then
            if y<y01 and y>y23 and x>x01 and self.initPos ~= 0 then
                self.shipSp[self.initPos]:setPosition(x,y)
                self.shipNum[self.initPos]:setPosition(x+40,y-40)
            end
            -- local targetX = self.furnNode:getPositionX()+(x-self.initX)
            -- if y < 570 or y > 880 or targetX < -280 or targetX > 0 then
            --     do return end
            -- end
            -- self.furnNode:setPositionX(targetX)
        elseif fn=="ended" then
            self.endPos = getIdx(x,y)
            if self.initPos ~= 0 and self.endPos ~= 0 and self.initPos ~= self.endPos then
                local t = self.shipList[self.initPos]
                self.shipList[self.initPos] = self.shipList[self.endPos]
                self.shipList[self.endPos] = t
                seaDrillWarVoApi:setData("curShip",self.shipList)
                resetShip()
            end
            if self.initPos ~= 0 and self.endPos == 0 then
                resetShip()
            end
            if self.initPos ~= 0 and self.initPos == self.endPos then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
                seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(self.shipList[self.initPos][1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg())
                resetShip()
            end
        end
    end,false,-(self.layerNum-1)*20-7,false)

    self.teamLayer:setTouchPriority(-(self.layerNum-1)*20-7)
    self.teamLayer:setTouchEnabled(true)
    resetShip()

end

function seaDrillWarTab1:addLife()
    self.lifeNode:removeAllChildrenWithCleanup(true)
    G_addLb(self.lifeNode,ccp(20,70),getlocal("activity_wheelFortune_rest_count"),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    local maxLife = seaDrillWarVoApi:getCfg("loseNumsLimit")
    self.curLife = seaDrillWarVoApi:getLife()
    for i=1,seaDrillWarVoApi:getCfg("loseNumsLimit"),1 do
        if i <= self.curLife then
            G_addSp(self.lifeNode,ccp(10+30*i,30),"seaDrillWar_life.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
        else
            G_addSp(self.lifeNode,ccp(10+30*i,30),"seaDrillWar_noLife.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
        end
    end
    if self.curLife < maxLife and seaDrillWarVoApi:getData("curState") < 7 and seaDrillWarVoApi:isOpen() then
        local buyCb = function()
            local priceList = seaDrillWarVoApi:getCfg("buyCost")
            local buyTimes = seaDrillWarVoApi:getData("curBuyTimes")
            local price
            if buyTimes+1 > #priceList then
                price = priceList[#priceList]
            else
                price = priceList[buyTimes+1]
            end
            local buyLimit = seaDrillWarVoApi:getCfg("buyLimit")
            if buyTimes >= buyLimit then
                G_showTipsDialog(getlocal("acXygj_dailyGiftPrompt1"))
            else
                local sendReq = function()
                    self:addLife()
                end
                seaDrillWarVoApi:showBuyLife(self.layerNum+1,self,price,sendReq)
            end
        end
        G_addBtn(self.lifeNode,self.layerNum,ccp(140,30),"","seaDrillWar_addBtn.png","seaDrillWar_addBtn.png",buyCb,{anchorCcp=ccp(0.5,0.5)})
    end
end

function seaDrillWarTab1:tick()
    if self.timeLb ~= nil and tolua.isnull(self.timeLb) == false then
        self.timeLb:setString(G_formatActiveDate(seaDrillWarVoApi:nextOpenTime() - base.serverTime))
        if seaDrillWarVoApi:isOpen() == true then
            self.startBtn:setEnabled(true)
            self.timeLb:setVisible(false)
        end
    end
    if self.timeLb2 ~= nil and tolua.isnull(self.timeLb2) == false then
        self.timeLb2:setString(getlocal("seaDrillWar_timeLb2",{G_getCountdownTimeStr(seaDrillWarVoApi:closeTime() - base.serverTime)}))
        if seaDrillWarVoApi:closeTime() <= base.serverTime then
            self.timeLb2:setString(getlocal("seaDrillWar_yxEnd"))
        end
    end
end
function seaDrillWarTab1:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarTab1:dispose()
    base:removeFromNeedRefresh(self)
    self:removePic()
    eventDispatcher:removeEventListener("seaDrillWar.startYX",self.eventListener1)
    eventDispatcher:removeEventListener("seaDrillWar.endYX",self.eventListener2)
end