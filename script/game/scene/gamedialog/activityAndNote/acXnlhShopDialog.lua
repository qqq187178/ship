acXnlhShopDialog = commonDialog:new()

function acXnlhShopDialog:new(acDialog,teamid)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.data = nil
    self.acDialog = acDialog or nil
    self.teamid = teamid or nil
    self.cacheTeam = nil  --从聊天过来直接跳转到队伍界面
    self.lastTime = 0
    G_ap("public/acXnlh/acXnlh")
    return nc;
end

function acXnlhShopDialog:initTableView()   
    self.timeLb1 = G_addLb(self.bgLayer,ccp(320,160),"",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acXnlhVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.xnlh)
            self.data = {}
            for k,v in pairs(sData.data.xnlh.list) do
                local team = {}
                team.teamid = v[1][1]
                team.boxid = v[1][2]
                team.curNum = #v[1]
                team.leaderReward = v[1][9]
                team.got = true
                team.memList = {}
                for k1,v1 in pairs(v) do
                    local member = {}
                    member.name = v1[5]
                    if v1[4] == 0 then
                        local names = Split(v1[5],"-")
                        member.name = acXnlhVoApi:getRobotName(tonumber(names[1]),tonumber(names[2]),tonumber(names[3]))
                    end
                    member.h1=v1[6]
                    member.h2=v1[7]
                    member.h3=v1[8]
                    member.gift = {}
                    for k2,v2 in pairs(v1[10]) do
                        local gift = {}
                        if next(v2) == nil then
                            gift.open = 0
                        else
                            gift.open = 1
                            gift.r = v2
                        end
                        table.insert(member.gift,gift)
                    end
                    table.insert(team.memList,member)
                end
                if team.teamid == self.teamid then 
                    self.cacheTeam = team
                end
                table.insert(self.data,team)
            end
            self.lastTime = base.serverTime
            self:initTitle()
        end
    end
    socketHelper:xnlh_list(callback,false)
end

function acXnlhShopDialog:initTitle()
    self.panelLineBg:setVisible(false)
    G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-80),"ac_xnlh_banner.png",{anchorCcp=ccp(0.5,1),noTouch=true})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-100), 5, "ac_xnlh_info",{anchorCcp=ccp(0.5,0.5)})
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    -- local ret = function()
    --     self:close()
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(50,G_SH-160),"","ac_xnlh_return.png","ac_xnlh_return.png",ret,{anchorCcp=ccp(0.5,0.5)})

    local timeStr = activityVoApi:getActivityTimeStr(0, 222222222)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})

    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addWrapLb(self.bgLayer,ccp(320,G_SH-160),getlocal("ac_xnlh_teamDesc"),G_getLS(22,18),500,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(255,243,145)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local tvH = 800
    if G_isIPad(1,2) == 1 then
        tvH = 630
    end
    self.tv = G_addTv(self.bgLayer,ccp(20,120),self.layerNum,CCSizeMake(600,tvH),callfun,callfun2,240,3,{anchorCcp=ccp(0,0)})


    local hyp = function()
        self:refreshData(true)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(320,100),getlocal("near_info_get_another"),"newUI_btn7.png","newUI_btn7.png",hyp,{anchorCcp=ccp(0.5,0.5)})

    if self.cacheTeam then
        acXnlhVoApi:showTeamInfo(self.cacheTeam,self.layerNum+1,false,self)
        self.cacheTeam = nil
    end
end

function acXnlhShopDialog:tvHandler(cell,idx,cellH)
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    for i=1,3,1 do
        local index = idx*3+i
        local team = self.data[index]
        if team == nil then
            do return end
        end
        G_addSp(cell,ccp(200*i-100,cellH/2),"ac_xnlh_boxBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.73})
        local mybox = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                acXnlhVoApi:showTeamInfo(team,self.layerNum+1,false,self)
            end
        end
        G_addWrapLb(cell,ccp(200*i-100,210),getlocal("ac_xnlh_memNum",{#team.memList,cfg.maxpeople}),G_getLS(20,16),280,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        G_addBtn(cell,self.layerNum,ccp(200*i-100,130),"","ac_xnlh_box"..team.boxid..".png","ac_xnlh_box"..team.boxid..".png",mybox,{anchorCcp=ccp(0.5,0.5),scale=0.73})
        
        G_addSp(cell,ccp(200*i-100,25),"ac_xnlh_button.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.73})
        local boxcfg = cfg.numrewardList[team.boxid]
        local type = boxcfg.giftType
        if type == 1 then
            local midx = boxcfg.rechargeCN
            if G_isGermony() == true then
                midx = boxcfg.rechargeGem
            end
            local moneyNum,mType = G_getMoneyName(midx)
            G_addLb(cell,ccp(200*i-100,25),getlocal("ac_dybjj_lb1",{moneyNum,mType}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        elseif type == 2 then
            G_addSp(cell,ccp(200*i-120,25),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
            G_addLb(cell,ccp(200*i-80,25),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        elseif type == 3 then
            G_addSp(cell,ccp(200*i-120,25),"newUI_resIcon_gold.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
            G_addLb(cell,ccp(200*i-80,25),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        end
    end
end

function acXnlhShopDialog:tick()
    if self.timeLb1 ~= nil and base.serverTime - self.lastTime <= 5 then
        self.timeLb1:setString(getlocal("ac_xnlh_sxlqz").." 00:00:0"..(5-(base.serverTime - self.lastTime)))
    else
        self.timeLb1:setString("")
    end
end

function acXnlhShopDialog:refreshData(kacd)
    print("换一批")
    if base.serverTime - self.lastTime < 5 then
        G_showTipsDialog(getlocal("ac_xnlh_sxlqz"))
        do return end
    end
    self.lastTime = base.serverTime
    self.timeLb1:setString(getlocal("ac_xnlh_sxlqz").." 00:00:05")
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acXnlhVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.xnlh)
            self.data = {}
            for k,v in pairs(sData.data.xnlh.list) do
                local team = {}
                team.teamid = v[1][1]
                team.boxid = v[1][2]
                team.curNum = #v[1]
                team.leaderReward = v[1][9]
                team.got = true
                team.memList = {}
                for k1,v1 in pairs(v) do
                    local member = {}
                    member.name = v1[5]
                    if v1[4] == 0 then
                        local names = Split(v1[5],"-")
                        member.name = acXnlhVoApi:getRobotName(tonumber(names[1]),tonumber(names[2]),tonumber(names[3]))
                    end
                    member.h1=v1[6]
                    member.h2=v1[7]
                    member.h3=v1[8]
                    member.gift = {}
                    for k2,v2 in pairs(v1[10]) do
                        local gift = {}
                        if next(v2) == nil then
                            gift.open = 0
                        else
                            gift.open = 1
                            gift.r = v2
                        end
                        table.insert(member.gift,gift)
                    end
                    table.insert(team.memList,member)
                end
                table.insert(self.data,team)
            end
            self.tv:reloadData()
            G_showTipsDialog(getlocal("ac_jhsr_lb7"))
        end
    end
    socketHelper:xnlh_list(callback,kacd)
end

function acXnlhShopDialog:dispose()
    G_rp("public/acXnlh/acXnlh")
end