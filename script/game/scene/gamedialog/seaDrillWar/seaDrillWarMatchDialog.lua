seaDrillWarMatchDialog = commonDialog:new()

function seaDrillWarMatchDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    return nc
end

function seaDrillWarMatchDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:initTitle()
end

function seaDrillWarMatchDialog:initTitle()
    self.plist = {}
    -- G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_selectBkg.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    self.enemyNode = CCNode:create()
    self.enemyNode:setPosition(0,0)
    self.bgLayer:addChild(self.enemyNode)

    self.enemys = seaDrillWarVoApi:getData("curEnemy")


    self.selected = 1
    if #self.enemys == 2 then
        self.selected = 0
    end

    if G_isIPad(1,2) == 1 then
        self:initEnemy2()
    else
        self:initEnemy()
    end

    if #self.enemys > 1 then
        G_addLb(self.bgLayer,ccp(320,440),getlocal("seaDrillWar_chooseEnemy"),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})
    end

    self.lifeNode = CCNode:create()
    self.lifeNode:setPosition(0,0)
    self.bgLayer:addChild(self.lifeNode)

    self.teamLayer = CCLayer:create()
    self.teamLayer:setPosition(0,0)
    self.bgLayer:addChild(self.teamLayer)

    self.teamNode = CCNode:create()
    self.teamNode:setPosition(0,0)
    self.teamLayer:addChild(self.teamNode)
    self.shipList = seaDrillWarVoApi:getData("curShip")

    self:addMyTeam()
    self:addLife()

    G_addLb(self.bgLayer,ccp(460,60),getlocal("seaDrillWar_yxScore",{seaDrillWarVoApi:getData("curScore")}),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(460,30),getlocal("seaDrillWar_winTimes",{seaDrillWarVoApi:getData("curWin")}),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local battle = function()
        if seaDrillWarVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("acOver"))
            eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
            self:close()
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local ret, sData = base:checkServerData(data)
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                local zk = sData.data.report.d.sdwreport
                local myEnemy = self.enemys[self.selected]
                local name = myEnemy.nickname
                if myEnemy.npcid then
                    if myEnemy.isName == 1 then
                        name = getlocal("seaDrillWar_npcName",{myEnemy.npcid})
                    else
                        name = seaDrillWarVoApi:getRobotName(myEnemy.param[1],myEnemy.param[2],myEnemy.param[3])
                    end
                end
                local enemyInfo = {name,myEnemy.pic,myEnemy.bpic,myEnemy.apic,myEnemy.score}
                local ships = seaDrillWarVoApi:getData("eventPool")
                seaDrillWarVoApi:showBattle(self.layerNum+1,enemyInfo,zk,ships)
                local cb1 = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                        seaDrillWarVoApi:initRank(sData.data.list)
                        eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                        eventDispatcher:dispatchEvent("seaDrillWar.task",{})
                        eventDispatcher:dispatchEvent("seaDrillWar.rank",{})
                        self:close()
                    end
                end
                socketHelper:seaDrillWar_rank(cb1)
            end
        end
        local troops,troopsnum = {},{}
        for k,v in pairs(self.shipList) do
            troops[k] = v[1]
            troopsnum[k] = v[2]
        end
        socketHelper:seaDrillWar_battle(cb,self.selected,troops,troopsnum)
    end
    self.battleBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(320,50),getlocal("alliance_challenge_fight"),"newUI_btn4.png","newUI_btn4.png",battle,{anchorCcp=ccp(0.5,0.5)})
    if self.selected == 0 then
        self.battleBtn:setEnabled(false)
    end
end

function seaDrillWarMatchDialog:initEnemy()
    self.enemyNode:removeAllChildrenWithCleanup(true)
    -- G_addSp(self.enemyNode,ccp(320,G_SH-80),"seaDrillWar_enemyBg.png",{anchorCcp=ccp(0.5,1)})
    G_addSp_noPlist(self.enemyNode,"public/seaDrillWar/seaDrillWar_enemyBg.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})

    local modeStr = getlocal("seaDrillWar_ppMode1")
    if seaDrillWarVoApi:isMode2() then
        modeStr = getlocal("seaDrillWar_ppMode2")
    end

    G_addLb(self.enemyNode,ccp(320,G_SH-125),modeStr,G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})

    local XList = {320}
    if #self.enemys == 2 then
        XList = {160,480}
    end

    for k,v in pairs(self.enemys) do
        local posX = XList[k]
        local select = function()
            self.selected = k
            self:initEnemy()
            self.battleBtn:setEnabled(true)
        end

        G_addSp(self.enemyNode,ccp(posX,G_SH-420),"seaDrillWar_enemyBg"..k..".png",{anchorCcp=ccp(0.5,0.5),callFun=select,touchNum=3,layerNum=self.layerNum})

        if k == self.selected then
            G_addSp(self.enemyNode,ccp(posX,G_SH-420),"seaDrillWar_enemySelected.png",{anchorCcp=ccp(0.5,0.5)})
            -- G_addScale9Sp(self.enemyNode,ccp(posX,G_SH-420),"seaDrillWar_enemyBg2.png",CCRect(0,0,0,0),CCSizeMake(300,400),{anchorCcp=ccp(0.5,0.5)})
        end

        local shipList = v.troops

        local power = seaDrillWarVoApi:getPower(shipList)
        local hard = v.type == 2 and true or false

        G_addLb(self.enemyNode,ccp(posX-130,G_SH-205),getlocal("seaDrillWar_winScore"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        local score = tostring(v.score)
        local addPic = "seaDrillWar_kzNumAdd.png"
        if hard then
            addPic = "seaDrillWar_bkzNumAdd.png"
        end
        G_addSp(self.enemyNode,ccp(posX-90,G_SH-205),addPic,{anchorCcp=ccp(0,0.5)})
        for i=1,#score,1 do
            local numSp = "seaDrillWar_kzNum"..string.sub(score,i,i)..".png"
            if hard then
                numSp = "seaDrillWar_bkzNum"..string.sub(score,i,i)..".png"
            end
            G_addSp(self.enemyNode,ccp(posX-90+20*i,G_SH-205),numSp,{anchorCcp=ccp(0,0.5)})
        end

        local head = playerVoApi:getPlayerPhotoSpGroup(v.pic,{v.bpic,v.apic},"unionDrill_picBg.png",nil)
        head:setPosition(ccp(posX,G_SH-280))
        head:setAnchorPoint(ccp(0.5,0.5))
        head:setOpacity(255)
        head:setScale(0.6)
        self.enemyNode:addChild(head,3)

        local name = v.nickname
        if v.npc or v.npcid then
            if v.isName == 1 then
                name = getlocal("seaDrillWar_npcName",{v.npcid})
            else
                name = seaDrillWarVoApi:getRobotName(v.param[1],v.param[2],v.param[3])
            end
        end
        G_addLb(self.enemyNode,ccp(posX,G_SH-340),name,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack})

        local sea = string.sub(v.area[1],3)
        local sealv = v.area[2]

        local areaBg = G_addSp(self.enemyNode,ccp(posX-80,G_SH-417),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.64})
        local areaSp = G_addSp(self.enemyNode,ccp(posX-80,G_SH-417),"seaDrillWar_seaArea"..sea..".png",{anchorCcp=ccp(0.5,0.5),scale=0.64})
        local areaLv = G_addLb(self.enemyNode,ccp(posX-45,G_SH-442),"LV."..sealv,16,{anchorCcp=ccp(1,0)})

        local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..seaDrillWarVoApi:getData("curSea")][1]
        if seaCfg.restrainAid == "ar"..sea then
            G_addLb(self.enemyNode,ccp(posX+20,G_SH-417),getlocal("seaDrillWar_kezhi"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(21,100,47)})
        elseif seaCfg.beRestrainedAid == "ar"..sea then
            G_addLb(self.enemyNode,ccp(posX+20,G_SH-417),getlocal("seaDrillWar_beikezhi"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(145,13,32)})
        else
            areaBg:setPositionX(posX)
            areaSp:setPositionX(posX)
            areaLv:setPositionX(posX+30)
        end

        local powerIcon = "seaDrillWar_kzPower.png"
        if hard then
            powerIcon = "seaDrillWar_bkzPower.png"
        end
        G_addSp(self.enemyNode,ccp(posX-60,G_SH-475),powerIcon,{anchorCcp=ccp(0.5,0.5)})
        local powerStr = tostring(power)
        for i=1,#powerStr,1 do
            local numSp = "seaDrillWar_kzNum"..string.sub(powerStr,i,i)..".png"
            if hard then
                numSp = "seaDrillWar_bkzNum"..string.sub(powerStr,i,i)..".png"
            end
            G_addSp(self.enemyNode,ccp(posX-55+22*i,G_SH-475),numSp,{anchorCcp=ccp(0.5,0.5)})
        end
        -- G_addLb(self.enemyNode,ccp(posX,G_SH-360),getlocal("world_war_power",{FormatNumber(power)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=powerColor})

        local posTb = {
            ccp(posX-90,G_SH-540),
            ccp(posX,G_SH-540),
            ccp(posX+90,G_SH-540),
            ccp(posX-90,G_SH-600),
            ccp(posX,G_SH-600),
            ccp(posX+90,G_SH-600),
        }
        for i=1,6,1 do
            local ship = shipList[i]
            if ship == nil then
                G_addSp(self.enemyNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
                G_addSp(self.enemyNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(ship.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
            else
                -- local item = {o={}}
                -- item.o[""..ship[1]] = ship[2]
                -- G_addItem(self.enemyNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
                local shipInfo = function()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
                    seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(ship[1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg(sea,sealv))
                end
                local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
                G_addSp(self.enemyNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
                G_addSp(self.enemyNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.2})
                G_addLb(self.enemyNode,ccp(posTb[i].x+35,posTb[i].y-30),ship[2],16,{anchorCcp=ccp(1,0),childNum=3})
            end
        end
    end
end


function seaDrillWarMatchDialog:initEnemy2()
    self.titleLabel:setVisible(false)
    self.closeBtn:setVisible(false)
    self.enemyNode:removeAllChildrenWithCleanup(true)
    G_addSp_noPlist(self.enemyNode,"public/seaDrillWar/seaDrillWar_enemyBg960.png",ccp(320,G_SH),{anchorCcp=ccp(0.5,1)})

    local nilFunc = function()
        self:close()
    end
    G_addBtn(self.enemyNode,self.layerNum,ccp(640,960),"","closeBtn_2020.png","closeBtn_Down_2020.png",nilFunc,{anchorCcp=ccp(1,1),childNum=3})

    local modeStr = getlocal("seaDrillWar_ppMode1")
    if seaDrillWarVoApi:isMode2() then
        modeStr = getlocal("seaDrillWar_ppMode2")
    end

    G_addLb(self.enemyNode,ccp(320,G_SH-25),modeStr,G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})

    local XList = {320}
    if #self.enemys == 2 then
        XList = {160,480}
    end

    for k,v in pairs(self.enemys) do
        local posX = XList[k]
        local select = function()
            self.selected = k
            if G_isIPad(1,2) == 1 then
                self:initEnemy2()
            else
                self:initEnemy()
            end
            self.battleBtn:setEnabled(true)
        end

        G_addSp(self.enemyNode,ccp(posX,G_SH-300),"seaDrillWar_enemyBg960_"..k..".png",{anchorCcp=ccp(0.5,0.5),callFun=select,touchNum=3,layerNum=self.layerNum})

        if k == self.selected then
            G_addSp(self.enemyNode,ccp(posX,G_SH-300),"seaDrillWar_enemySelected960.png",{anchorCcp=ccp(0.5,0.5)})
            -- G_addScale9Sp(self.enemyNode,ccp(posX,G_SH-420),"seaDrillWar_enemyBg2.png",CCRect(0,0,0,0),CCSizeMake(300,400),{anchorCcp=ccp(0.5,0.5)})
        end

        local shipList = v.troops

        local power = seaDrillWarVoApi:getPower(shipList)
        local hard = v.type == 2 and true or false

        G_addLb(self.enemyNode,ccp(posX-130,G_SH-90),getlocal("seaDrillWar_winScore"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        local score = tostring(v.score)
        local addPic = "seaDrillWar_kzNumAdd.png"
        if hard then
            addPic = "seaDrillWar_bkzNumAdd.png"
        end
        G_addSp(self.enemyNode,ccp(posX-90,G_SH-90),addPic,{anchorCcp=ccp(0,0.5)})
        for i=1,#score,1 do
            local numSp = "seaDrillWar_kzNum"..string.sub(score,i,i)..".png"
            if hard then
                numSp = "seaDrillWar_bkzNum"..string.sub(score,i,i)..".png"
            end
            G_addSp(self.enemyNode,ccp(posX-90+20*i,G_SH-90),numSp,{anchorCcp=ccp(0,0.5)})
        end

        local head = playerVoApi:getPlayerPhotoSpGroup(v.pic,{v.bpic,v.apic},"unionDrill_picBg.png",nil)
        head:setPosition(ccp(posX,G_SH-160))
        head:setAnchorPoint(ccp(0.5,0.5))
        head:setOpacity(255)
        head:setScale(0.6)
        self.enemyNode:addChild(head,3)

        local name = v.nickname
        if v.npc or v.npcid then
            if v.isName == 1 then
                name = getlocal("seaDrillWar_npcName",{v.npcid})
            else
                name = seaDrillWarVoApi:getRobotName(v.param[1],v.param[2],v.param[3])
            end
        end
        G_addLb(self.enemyNode,ccp(posX,G_SH-220),name,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack})

        local sea = string.sub(v.area[1],3)
        local sealv = v.area[2]

        local areaBg = G_addSp(self.enemyNode,ccp(posX-80,G_SH-290),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.64})
        local areaSp = G_addSp(self.enemyNode,ccp(posX-80,G_SH-290),"seaDrillWar_seaArea"..sea..".png",{anchorCcp=ccp(0.5,0.5),scale=0.64})
        local areaLv = G_addLb(self.enemyNode,ccp(posX-45,G_SH-315),"LV."..sealv,16,{anchorCcp=ccp(1,0)})

        local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..seaDrillWarVoApi:getData("curSea")][1]
        if seaCfg.restrainAid == "ar"..sea then
            G_addLb(self.enemyNode,ccp(posX+20,G_SH-290),getlocal("seaDrillWar_kezhi"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(21,100,47)})
        elseif seaCfg.beRestrainedAid == "ar"..sea then
            G_addLb(self.enemyNode,ccp(posX+20,G_SH-290),getlocal("seaDrillWar_beikezhi"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(145,13,32)})
        else
            areaBg:setPositionX(posX)
            areaSp:setPositionX(posX)
            areaLv:setPositionX(posX+30)
        end

        local powerIcon = "seaDrillWar_kzPower.png"
        if hard then
            powerIcon = "seaDrillWar_bkzPower.png"
        end
        G_addSp(self.enemyNode,ccp(posX-60,G_SH-345),powerIcon,{anchorCcp=ccp(0.5,0.5)})
        local powerStr = tostring(power)
        for i=1,#powerStr,1 do
            local numSp = "seaDrillWar_kzNum"..string.sub(powerStr,i,i)..".png"
            if hard then
                numSp = "seaDrillWar_bkzNum"..string.sub(powerStr,i,i)..".png"
            end
            G_addSp(self.enemyNode,ccp(posX-55+22*i,G_SH-345),numSp,{anchorCcp=ccp(0.5,0.5)})
        end
        -- G_addLb(self.enemyNode,ccp(posX,G_SH-360),getlocal("world_war_power",{FormatNumber(power)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=powerColor})

        local posTb = {
            ccp(posX-90,G_SH-410),
            ccp(posX,G_SH-410),
            ccp(posX+90,G_SH-410),
            ccp(posX-90,G_SH-470),
            ccp(posX,G_SH-470),
            ccp(posX+90,G_SH-470),
        }
        for i=1,6,1 do
            local ship = shipList[i]
            if ship == nil then
                G_addSp(self.enemyNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
                G_addSp(self.enemyNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(ship.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
            else
                -- local item = {o={}}
                -- item.o[""..ship[1]] = ship[2]
                -- G_addItem(self.enemyNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
                local shipInfo = function()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
                    seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(ship[1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg(sea,sealv))
                end
                local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
                G_addSp(self.enemyNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
                G_addSp(self.enemyNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.2})
                G_addLb(self.enemyNode,ccp(posTb[i].x+35,posTb[i].y-30),ship[2],16,{anchorCcp=ccp(1,0),childNum=3})
            end
        end
    end
end

function seaDrillWarMatchDialog:addMyTeam()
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
        G_addSp(self.teamNode,ccp(320,420),"seaDrillWar_myTeam.png",{anchorCcp=ccp(0.5,1)})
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

        if curLv < #seaDrillWarVoApi:getCfg("areaList")["ar"..sea] then
            local lvUp = function()
                seaDrillWarVoApi:showSeaLvUp(self.layerNum+1,self)
            end
            local sjbtn = G_addBtn(self.teamNode,self.layerNum,ccp(160,282),"","seaDrillWar_lvUp.png","seaDrillWar_lvUp.png",lvUp,{anchorCcp=ccp(0.5,0.5)})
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
    end,false,-(self.layerNum-1)*20-3,false)

    self.teamLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.teamLayer:setTouchEnabled(true)
    resetShip()

end

function seaDrillWarMatchDialog:addLife()
    self.lifeNode:removeAllChildrenWithCleanup(true)
    G_addLb(self.lifeNode,ccp(20,70),getlocal("activity_wheelFortune_rest_count"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local maxLife = seaDrillWarVoApi:getCfg("loseNumsLimit")
    self.curLife = seaDrillWarVoApi:getLife()
    for i=1,seaDrillWarVoApi:getCfg("loseNumsLimit"),1 do
        if i <= self.curLife then
            G_addSp(self.lifeNode,ccp(10+30*i,30),"seaDrillWar_life.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
        else
            G_addSp(self.lifeNode,ccp(10+30*i,30),"seaDrillWar_noLife.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
        end
    end
    if self.curLife < maxLife then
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

function seaDrillWarMatchDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarMatchDialog:dispose()
    self:removePic()
end