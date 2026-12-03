acQsjcTab1 = commonDialog:new()

function acQsjcTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acZqjl")
    return nc
end

function acQsjcTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acQsjcTab1:initTableView()
    self:initTitle()
end

function acQsjcTab1:initTitle()
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    local addH = 60
    
    -- local function close()
    --     PlayEffect(audioCfg.mouseClick,self.resetVolume)    
    --     return self:close()
    -- end
    -- local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "ac_qsjc_cha.png", "ac_qsjc_cha.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
    -- self.closeBtnItem = btnClose
    -- self.closeBtn = btnMenu
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()

    local myDb = acQsjcVoApi:getDb()
    
    G_addSp(self.bgLayer,ccp(100,G_SH-100-addH),"ac_qsjc_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(40,G_SH-100-addH),40,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.db1Num = G_addLb(self.bgLayer,ccp(100,G_SH-100-addH),myDb[1],20,{anchorCcp=ccp(0.5,0.5)})
    local getway1 = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
        local td = getWay2Dialog:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("accessory_sourceDesc"), width = 540, height = 730, dataTb={acType="qsjc", wayTb=cfg.getP1}}
        td:init(params)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,G_SH-100-addH),"","ac_qsjc_plus.png","ac_qsjc_plus.png",getway1,{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(100,G_SH-140-addH),"ac_qsjc_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(40,G_SH-140-addH),40,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.db2Num = G_addLb(self.bgLayer,ccp(100,G_SH-140-addH),myDb[2],20,{anchorCcp=ccp(0.5,0.5)})
    local getway2 = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
        local td = getWay2Dialog:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("accessory_sourceDesc"), width = 540, height = 730, dataTb={acType="qsjc", wayTb=cfg.getP2}}
        td:init(params)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,G_SH-140-addH),"","ac_qsjc_plus.png","ac_qsjc_plus.png",getway2,{anchorCcp=ccp(0.5,0.5)})

    local nowYear = cfg.acYear
    self.curGroup = vo.todayGroup[1]

    G_addSp(self.bgLayer,ccp(320,G_SH-100-addH),"ac_qsjc_dateBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.dateLb = G_addLb(self.bgLayer,ccp(320,G_SH-100-addH),getlocal("ac_qsjc_day",{cfg.guessEDate[self.curGroup][1],cfg.guessEDate[self.curGroup][2]}),24,{anchorCcp=ccp(0.5,0.5)})

    local changeCb = function()
        if self.curGroup ~= acQsjcVoApi:firstGroup() then
            self:changeTab(self.curGroup-1)
        end
    end
    local changeCb2 = function()
        if self.curGroup ~= acQsjcVoApi:lastGroup() then
            self:changeTab(self.curGroup+1)
        end
    end
    self.leftBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(240,G_SH-100-addH),"","ac_qsjc_jtLeft.png","ac_qsjc_jtLeft.png",changeCb,{anchorCcp=ccp(0.5,0.5)})
    self.rightBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(400,G_SH-100-addH),"","ac_qsjc_jtRight.png","ac_qsjc_jtRight.png",changeCb2,{anchorCcp=ccp(0.5,0.5)})
    
    if self.curGroup == acQsjcVoApi:firstGroup() then
        self.leftBtn:setVisible(false)
    else
        self.leftBtn:setVisible(true)
    end
    if self.curGroup == acQsjcVoApi:lastGroup() then
        self.rightBtn:setVisible(false)
    else
        self.rightBtn:setVisible(true)
    end
    self.redPoint = G_addSp(self.bgLayer,ccp(410,G_SH-90-addH),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    if acQsjcVoApi:showRedPoint() == false then
        self.redPoint:setVisible(false)
    end
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 4, "ac_qsjc_info",{anchorCcp=ccp(0.5,0.5)})
    local showSc = function()
        require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcScDialog")
        local openDialog=acQsjcScDialog:new()
        local sd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_qsjc_scxx"), true, self.layerNum+1)
        sceneGame:addChild(sd,self.layerNum+1) 
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-90-addH),"","new_info_btn.png","new_info_btn.png",showSc,{anchorCcp=ccp(0.5,0.5)})

    local function refreshFun()
        self:changeTab(self.curGroup)
    end
    local showLog = function()
        require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcLogDialog")
        local openDialog=acQsjcLogDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,720),refreshFun)
        sceneGame:addChild(sd,self.layerNum+1)
    end
    local logBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-150-addH),"","ac_qsjc_log.png","ac_qsjc_log.png",showLog,{anchorCcp=ccp(0.5,0.5)})
    local logRedSp = G_addSp(logBtn, ccp(G_getW(logBtn)-15,G_getH(logBtn)-15), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
    local canQuickDraw = acQsjcVoApi:canQuickDrawFun()
    logRedSp:setVisible(canQuickDraw)
    self.logRedSp = logRedSp

    self.jzTimeLb = G_addWrapLb(self.bgLayer,ccp(320,G_SH-160-addH),acQsjcVoApi:getTimeStr(self.curGroup),G_getLS(20,16),315,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(58,96,83)})

    self.infos = acQsjcVoApi:getInfoByGroup(self.curGroup)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local lenFunc = function()
        local len = 0
        for k,v in pairs(self.infos) do
            len = len+1
        end
        return len
    end
    self.tv = G_addTv(self.bgLayer,ccp(5,50),self.layerNum,CCSizeMake(630,G_SH-236-addH),callfun,callfun2,350,1,{anchorCcp=ccp(0,0),getLenFun=lenFunc})

    local tomorrowRace = 0
    if vo and vo.tomorrowRaceNum then
        tomorrowRace = vo.tomorrowRaceNum
    end
    if tomorrowRace > 0 then
        G_addLb(self.bgLayer,ccp(320,25),getlocal("ac_qsjc_mrbs",{tomorrowRace}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    G_commonStringSave2("ac_qsjc_lastTab",""..#vo.todayGroup)
end

function acQsjcTab1:tvHandler(cell,idx,cellH)
    G_addSp(cell,ccp(315,175),"ac_qsjc_gameBg.png",{anchorCcp=ccp(0.5,0.5)})
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()
    local info = self.infos[idx+1]
    local raceCfg = cfg.guessList["d"..self.curGroup][info.key]
    G_addLb(cell,ccp(315,335),getlocal("ac_qsjc_stage"..raceCfg.group),20,{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(cell,ccp(315,340),"VS",22,{anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell,ccp(315,295),"ac_qsjc_vs.png",{anchorCcp=ccp(0.5,0.5)})
    local timeCfg = G_clone(acQsjcVoApi:getGameTime(raceCfg))
    local time = timeCfg[1]
    local time2 = ":00"
    if timeCfg[2] > 0 then
        time2 = ":"..timeCfg[2]
    end
    -- if G_isGermony() then
    --     time = time - 6
    --     if time < 0 then
    --         time = time + 24
    --     end
    -- end
    local minStr = ""..time
    if time < 10 then
        minStr = "0"..time
    end
    G_addLb(cell,ccp(315,255),minStr..time2,18,{anchorCcp=ccp(0.5,0.5)})
    if raceCfg.nextDays and G_isGermony() == false then
        G_addLb(cell,ccp(350,260),"+1",18,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorYellow})
    end
    -- G_addLb(cell,ccp(315,220),getlocal("ac_qsjc_rc",{info.totalNum}),18,{anchorCcp=ccp(0.5,0.5)})

    local t1 = info.team1
    local t2 = info.team2
    G_addSp(cell,ccp(160,280),"ac_qsjc_flag"..t1..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell,ccp(470,280),"ac_qsjc_flag"..t2..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(60,335),getlocal("ac_qsjc_country"..t1),18,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(570,335),getlocal("ac_qsjc_country"..t2),18,{anchorCcp=ccp(0.5,0.5)})

    local all = {
        info.team1Duzhu[1] + info.team2Duzhu[1] + info.tieDuzhu[1],
        (info.team1Duzhu[2] or 0) + (info.team2Duzhu[2] or 0) + (info.tieDuzhu[2] or 0)
    }
    acQsjcVoApi:addXzBar(cell,info.team1Duzhu,info.tieDuzhu,info.team2Duzhu,all,raceCfg.group)

    local isAdd = function()
        return info.myTeam1Duzhu[1] > 0 or info.myTeam2Duzhu[1] > 0 or info.myTieDuzhu[1] > 0 or (info.myTeam1Duzhu[2] and info.myTeam1Duzhu[2] > 0) or (info.myTeam2Duzhu[2] and info.myTeam2Duzhu[2] > 0) or (info.myTieDuzhu[2] and info.myTieDuzhu[2] > 0)
    end

    local guessSt = acQsjcVoApi:getGuessST()
    local guessEt = acQsjcVoApi:getGuessET()

    local xiazhuCb1 = function()
        if base.serverTime > os.time({year=cfg.acYear,month=cfg.guessEDate[self.curGroup][1],day=cfg.guessEDate[self.curGroup][2],hour=guessEt[1],minute=guessEt[2]}) then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcyjz"))
            return
        end
        if base.serverTime < os.time({year=cfg.acYear,month=cfg.guessSDate[self.curGroup][1],day=cfg.guessSDate[self.curGroup][2],hour=guessSt[1],minute=guessSt[2]}) then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcswks"))
            return
        end
        local height = 540

        if raceCfg.group >= 2 then
            height = 720
        end

        require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcXzDialog")
        local openDialog=acQsjcXzDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,height),self,self.curGroup,info.key,info.team1,isAdd,1)
        sceneGame:addChild(sd,self.layerNum+1) 
    end
    local xzBtn1 = G_addBtn(cell,self.layerNum,ccp(140,50),getlocal("ac_qsjc_win"),"newUI_btn4.png","newUI_btn4.png",xiazhuCb1,{anchorCcp=ccp(0.5,0.5)})

    local xiazhuCb2 = function()
        if base.serverTime > os.time({year=cfg.acYear,month=cfg.guessEDate[self.curGroup][1],day=cfg.guessEDate[self.curGroup][2],hour=guessEt[1],minute=guessEt[2]}) then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcyjz"))
            return
        end
        if base.serverTime < os.time({year=cfg.acYear,month=cfg.guessSDate[self.curGroup][1],day=cfg.guessSDate[self.curGroup][2],hour=guessSt[1],minute=guessSt[2]}) then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcswks"))
            return
        end
        local height = 540

        if raceCfg.group >= 2 then
            height = 720
        end
        require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcXzDialog")
        local openDialog=acQsjcXzDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,height),self,self.curGroup,info.key,info.team2,isAdd,2)
        sceneGame:addChild(sd,self.layerNum+1) 
    end
    local xzBtn2 = G_addBtn(cell,self.layerNum,ccp(490,50),getlocal("ac_qsjc_win"),"newUI_btn4.png","newUI_btn4.png",xiazhuCb2,{anchorCcp=ccp(0.5,0.5)})

    local xzBtn3
    if raceCfg.group == 1 then
        local xiazhuCb3 = function()
            if base.serverTime > os.time({year=cfg.acYear,month=cfg.guessEDate[self.curGroup][1],day=cfg.guessEDate[self.curGroup][2],hour=guessEt[1],minute=guessEt[2]}) then
                G_showTipsDialog(getlocal("ac_qsjc_jrjcyjz"))
                return
            end
            if base.serverTime < os.time({year=cfg.acYear,month=cfg.guessSDate[self.curGroup][1],day=cfg.guessSDate[self.curGroup][2],hour=guessSt[1],minute=guessSt[2]}) then
                G_showTipsDialog(getlocal("ac_qsjc_jrjcswks"))
                return
            end
            local height = 540
    
            if raceCfg.group >= 2 then
                height = 720
            end
            require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcXzDialog")
            local openDialog=acQsjcXzDialog:new()
            local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,height),self,self.curGroup,info.key,{info.team1,info.team2},isAdd,3)
            sceneGame:addChild(sd,self.layerNum+1) 
        end
        xzBtn3 = G_addBtn(cell,self.layerNum,ccp(315,50),getlocal("ac_qsjc_tie"),"newUI_btn4.png","newUI_btn4.png",xiazhuCb3,{anchorCcp=ccp(0.5,0.5)})
    end

    local addX = 30
    if info.myTeam1Duzhu[1] > 0 or (info.myTeam1Duzhu[2] and info.myTeam1Duzhu[2] > 0) then
        xzBtn2:setEnabled(false)
        if xzBtn3 then
            xzBtn3:setEnabled(false)
            G_addWrapLb(cell,ccp(315,100),getlocal("ac_qsjc_yxdf"),18,150,{anchorCcp=ccp(0.5,0.5)})
        end
        G_addItem(cell,self.layerNum,ccp(70+addX,90),25,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        -- G_addItem(cell,self.layerNum,ccp(130,90),25,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        G_addLb(cell,ccp(105+addX,90),info.myTeam1Duzhu[1],18,{anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(cell,ccp(160,90),info.myTeam1Duzhu[2] or "0",18,{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(490,100),getlocal("ac_qsjc_yxdf"),18,{anchorCcp=ccp(0.5,0.5)})
    end
    if info.myTeam2Duzhu[1] > 0 or (info.myTeam2Duzhu[2] and info.myTeam2Duzhu[2] > 0) then
        xzBtn1:setEnabled(false)
        if xzBtn3 then
            xzBtn3:setEnabled(false)
            G_addWrapLb(cell,ccp(315,100),getlocal("ac_qsjc_yxdf"),18,150,{anchorCcp=ccp(0.5,0.5)})
        end
        G_addItem(cell,self.layerNum,ccp(410+addX,90),25,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        -- G_addItem(cell,self.layerNum,ccp(470,90),25,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        G_addLb(cell,ccp(445+addX,90),info.myTeam2Duzhu[1],20,{anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(cell,ccp(500,90),info.myTeam2Duzhu[2] or "0",18,{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(140,100),getlocal("ac_qsjc_yxdf"),18,{anchorCcp=ccp(0.5,0.5)})
    end
    if info.myTieDuzhu[1] > 0 or (info.myTieDuzhu[2] and info.myTieDuzhu[2] > 0) then
        xzBtn1:setEnabled(false)
        xzBtn2:setEnabled(false)
        G_addItem(cell,self.layerNum,ccp(250+addX,90),25,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        -- G_addItem(cell,self.layerNum,ccp(310,90),25,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        G_addLb(cell,ccp(285+addX,90),info.myTieDuzhu[1],20,{anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(cell,ccp(340,90),info.myTieDuzhu[2] or "0",18,{anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(cell,ccp(140,100),getlocal("ac_qsjc_yxpj"),18,150,{anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(cell,ccp(490,100),getlocal("ac_qsjc_yxpj"),18,150,{anchorCcp=ccp(0.5,0.5)})
    end

end

function acQsjcTab1:tick()
    if self.jzTimeLb then
        self.jzTimeLb:setString(acQsjcVoApi:getTimeStr(self.curGroup))
    end
end

function acQsjcTab1:updateUI()
    if self and self.bgLayer and self.leftBtn and self.db1Num then
        self:changeTab(self.curGroup)
    end
end

function acQsjcTab1:changeTab(tab)
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()
    self.curGroup = tab
    self.dateLb:setString(getlocal("ac_qsjc_day",{cfg.guessEDate[self.curGroup][1],cfg.guessEDate[self.curGroup][2]}))
    self.jzTimeLb:setString(acQsjcVoApi:getTimeStr(self.curGroup))
    self.infos = acQsjcVoApi:getInfoByGroup(self.curGroup)

    local canQuickDraw = acQsjcVoApi:canQuickDrawFun()
    self.logRedSp:setVisible(canQuickDraw)
    self.tv:reloadData()
    -- if self.redPoint and tab == vo.todayGroup[#vo.todayGroup] then
    --     self.redPoint:setVisible(false)
    -- end
    self.db1Num:setString(acQsjcVoApi:getDb()[1])
    self.db2Num:setString(acQsjcVoApi:getDb()[2])
    if tab == acQsjcVoApi:firstGroup() then
        self.leftBtn:setVisible(false)
    else
        self.leftBtn:setVisible(true)
    end
    if tab == acQsjcVoApi:lastGroup() then
        self.rightBtn:setVisible(false)
    else
        self.rightBtn:setVisible(true)
    end
end

function acQsjcTab1:dispose()

    G_rp("public/acZqjl")
end