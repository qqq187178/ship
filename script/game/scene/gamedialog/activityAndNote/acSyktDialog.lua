acSyktDialog = commonDialog:new()

function acSyktDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    G_ap("public/acSykt/acSykt")
    G_ap("public/acSykt/acSykt2")
    return nc;
end

function acSyktDialog:initTableView()    
    self.timeList = {0,0,0,0}
    self.timeLbList = {nil,nil,nil,nil}
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acSyktVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.sykt)
            self:initTitle()
        end
    end
    socketHelper:sykt_refresh(callback)
    -- self:initTitle()
end

function acSyktDialog:initTitle()
    self.panelLineBg:setVisible(false)
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()

    self:addForeverEff()
    -- G_addSp_noPlist(self.bgLayer,"public/acSykt/ac_sykt_bkg.jpg",ccp(0,G_SH-80),{anchorCcp=ccp(0,1)})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-100), 5, "ac_sykt_info",{anchorCcp=ccp(0.5,0.5)})

    local log = function()
        print("展示抽奖记录")
        local cjLog = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sykt.report then
                local record={}
                for k,v in pairs(sData.data.sykt.report) do
                    local reward=FormatItem(v[2])
                    local color = {G_ColorWhite}
                    local titleS = getlocal("ac_sykt_ktjg")
                    if v[3] == 1 then
                        titleS = getlocal("ac_sykt_ktjg2")
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
            end
        end
        socketHelper:sykt_report(cjLog)
    end
    self.logBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-60,G_SH-150),"","ac_sykt_log.png","ac_sykt_log.png",log,{anchorCcp=ccp(0.5,0.5)})

    local preview = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSyktRewardDialog"
        local openDialog=acSyktRewardDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720),self)
        sceneGame:addChild(sd,self.layerNum+1)   
    end
    self.previewBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(60,G_SH-150),"","ac_sykt_reward.png","ac_sykt_reward.png",preview,{anchorCcp=ccp(0.5,0.5)})

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 4
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(160,200)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local curState = 0
            if vo and vo.queue and vo.queue[idx+1] then
                curState = vo.queue[idx+1][1]
            end
            local cb0 = function()
                
            end
            local cb1 = function()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acSyktTransDialog"
                local openDialog=acSyktTransDialog:new()
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 620),self,idx+1)
                sceneGame:addChild(sd,self.layerNum+1)  
            end
            local cb2 = function()
                vo.queue[idx+1][3] = self.timeList[idx+1]
                require "luascript/script/game/scene/gamedialog/activityAndNote/acSyktTransDialog"
                local openDialog=acSyktTransDialog:new()
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 620),self,idx+1)
                sceneGame:addChild(sd,self.layerNum+1)  
            end
            local cb3 = function()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acSyktTransDialog"
                local openDialog=acSyktTransDialog:new()
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 620),self,idx+1)
                sceneGame:addChild(sd,self.layerNum+1)  
            end
            if curState == 0 then
                G_addBtn(cell,self.layerNum,ccp(80,100),"","ac_sykt_idle.png","ac_sykt_idle.png",cb0,{anchorCcp=ccp(0.5,0.5)})
                self.timeList[idx+1] = 0
                self.timeLbList[idx+1] = nil
            else
                if curState == 1 then
                    -- G_addSp(cell,ccp(80,100),"ac_sykt_q"..vo.queue[idx+1][2]..".png",{anchorCcp=ccp(0.5,0.5)})
                    G_addBtn(cell,self.layerNum,ccp(80,100),"","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png",cb1,{anchorCcp=ccp(0.5,0.5)})
                    local time = 0
                    if vo and vo.queue and vo.queue[idx+1] then
                        time = vo.queue[idx+1][3]
                    end
                    local timeLb = G_addLb(cell,ccp(80,60),self:formatTime(time),20,{anchorCcp=ccp(0.5,0.5)})
                    self.timeList[idx+1] = time
                    self.timeLbList[idx+1] = timeLb
                    G_addSp(cell,ccp(20,60),"ac_sykt_time1.png",{anchorCcp=ccp(0.5,0.5)})
                    G_addBtn(cell,self.layerNum,ccp(80,30),getlocal("ac_sykt_ddys"),"ac_sykt_transBtn.png","ac_sykt_transBtn.png",cb1,{anchorCcp=ccp(0.5,0.5)})
                end
                if curState == 2 then
                    -- G_addSp(cell,ccp(80,100),"ac_sykt_q"..vo.queue[idx+1][2]..".png",{anchorCcp=ccp(0.5,0.5)})
                    G_addBtn(cell,self.layerNum,ccp(80,100),"","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png",cb2,{anchorCcp=ccp(0.5,0.5)})
                    local time = 0
                    if vo and vo.queue and vo.queue[idx+1] then
                        time = vo.queue[idx+1][3]
                    end
                    local timeLb = G_addLb(cell,ccp(80,60),self:formatTime(time),20,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorGreen})
                    self.timeList[idx+1] = time
                    self.timeLbList[idx+1] = timeLb
                    G_addSp(cell,ccp(20,60),"ac_sykt_time2.png",{anchorCcp=ccp(0.5,0.5)})
                    G_addBtn(cell,self.layerNum,ccp(80,30),getlocal("ac_sykt_ljys"),"ac_sykt_transBtn.png","ac_sykt_transBtn.png",cb2,{anchorCcp=ccp(0.5,0.5)})
                    G_addOneEff(cell,ccp(80,100),10,"ac_sykt_training",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
                end
                if curState == 3 then
                    -- G_addSp(cell,ccp(80,100),"ac_sykt_q"..vo.queue[idx+1][2]..".png",{anchorCcp=ccp(0.5,0.5)})
                    G_addBtn(cell,self.layerNum,ccp(80,100),"","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png","ac_sykt_q"..(vo.queue[idx+1][2]-1)..".png",cb3,{anchorCcp=ccp(0.5,0.5)})
                    G_addSp(cell,ccp(80,100),"ac_sykt_lqBtn.png",{anchorCcp=ccp(0.5,0.5)})
                    self.timeList[idx+1] = 0
                    self.timeLbList[idx+1] = nil
                    G_addBtn(cell,self.layerNum,ccp(80,30),getlocal("ac_sykt_djsh"),"ac_sykt_transBtn.png","ac_sykt_transBtn.png",cb3,{anchorCcp=ccp(0.5,0.5)})
                    G_addOneEff(cell,ccp(80,100),10,"ac_sykt_canReward",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd1 = LuaEventHandler:createHandler(cb1)
    self.queue = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(640,200),nil)
    self.queue:setPosition(0,150)
    self.queue:setAnchorPoint(ccp(0,0))
    self.queue:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(self.queue,1)


    local yjlq = function()
        local hasReward = false
        for k,v in pairs(vo.queue) do
            if v[1] == 3 then
                hasReward = true
                break
            end
        end
        if hasReward == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sykt_myklqdjl"),28)
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local acVo = acSyktVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.sykt)
                self.queue:reloadData()
                FormatItem2(sData.data.sykt.reward,true,true)
            end
        end
        socketHelper:sykt_reward(-1,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(200,80),getlocal("play_oneKey1"),"newUI_btn1.png","newUI_btn1.png",yjlq,{anchorCcp=ccp(0.5,0.5)})

    local ktTimes = 0
    if vo and vo.ktTimes then
        ktTimes = vo.ktTimes
    end
    self.ktLb = G_addWrapLb(self.bgLayer,ccp(470,130),getlocal("ac_sykt_ktcs",{ktTimes}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})

    local kt = function() 
        local canKt = false
        for k,v in pairs(vo.queue) do
            if v[1] == 0 then
                canKt = true
                break
            end
        end
        if canKt then
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.sykt then
                    local acVo = acSyktVoApi:getAcVo()
                    acVo:updateSpecialData(sData.data.sykt)
                    self.ktLb:setString(getlocal("ac_sykt_ktcs",{sData.data.sykt.freeNum}))
                    G_dadian2("ac_sykt_ktcs",1)
                    if sData.data.sykt.freeNum == 0 then
                        self.ktBtn:setEnabled(false)
                    end
                    if sData.data.sykt.success == true then
                        self.queue:reloadData()
                    else
                        FormatItem2(sData.data.sykt.reward,true,true)
                    end
                end
            end
            self:addKtEff()
            socketHelper:sykt_explore(cb)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sykt_dlym"),28)
        end
    end
    self.ktBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(440,80),getlocal("ac_sykt_kskt"),"newUI_btn1.png","newUI_btn1.png",kt,{anchorCcp=ccp(0.5,0.5)})
    if ktTimes == 0 then
        self.ktBtn:setEnabled(false)
    end
end

function acSyktDialog:formatTime(time)
    local hour = math.floor(time/3600)
    time = time%3600
    local minute = math.floor(time/60)
    time = time%60
    local second = time
    if hour<10 then
        hour = "0"..hour
    end
    if minute < 10 then
        minute = "0"..minute
    end
    if second < 10 then
        second = "0"..second
    end
    return hour..":"..minute..":"..second
end

function acSyktDialog:tick()
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()
    for k,v in pairs(self.timeList) do
        if v > 0 and vo.queue and vo.queue[k][1] == 2 then
            v = v-1
            self.timeList[k] = v
            self.timeLbList[k]:setString(self:formatTime(v))
            if v == 0 then
                local function callback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        local acVo = acSyktVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.sykt)
                        self.queue:reloadData()
                    end
                end
                socketHelper:sykt_refresh(callback)
            end
        end
    end
end

function acSyktDialog:addForeverEff()
    G_addSp(self.bgLayer,ccp(320, 218),"ac_sykt_seaFro.png",{anchorCcp=ccp(0.5,0.5),childNum=0})
    -- G_addSp(self.bgLayer,ccp(320, 619.5),"ac_sykt_seaMid.png",{anchorCcp=ccp(0.5,0.5)})
    G_addOneEff(self.bgLayer,ccp(320,593),10,"ac_sykt_sea",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=2})
    G_addSp(self.bgLayer,ccp(320, 877),"ac_sykt_seaBeh.png",{anchorCcp=ccp(0.5,0.5),childNum=G_isIPad(-1,0)})

    self.downBoat = G_addSp(self.bgLayer,ccp(166.5, 457),"ac_sykt_downboat.png",{anchorCcp=ccp(0.5,0.5)})
    local dbmove1 = CCMoveBy:create(1,CCPointMake(0,-10))
    local dbmove2 = CCMoveBy:create(1,CCPointMake(0,10))
    local dbrot1 = CCRotateTo:create(0.66, -1)
    local dbrot2 = CCRotateTo:create(0.66, 2)
    local dbrot3 = CCRotateTo:create(0.66, 1)
    local dbarr1 = CCArray:create()
    dbarr1:addObject(dbmove1)
    dbarr1:addObject(dbmove2)
    local dbSeq1 = CCSequence:create(dbarr1)
    local dbarr2 = CCArray:create()
    dbarr2:addObject(dbrot1)
    dbarr2:addObject(dbrot2)
    dbarr2:addObject(dbrot3)
    local dbSeq2 = CCSequence:create(dbarr2)
    local dbaction = CCSpawn:createWithTwoActions(dbSeq1,dbSeq2)
    local dbrep = CCRepeatForever:create(dbaction)
    self.downBoat:runAction(dbrep)

    G_addOneEff(self.bgLayer,ccp(166.5,440),10,"ac_sykt_downBoatSh",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=2})

    self.upBoat = G_addSp(self.bgLayer,ccp(233, 763.5),"ac_sykt_upboat.png",{anchorCcp=ccp(0.5,0.5)})
    local ubmove1 = CCMoveBy:create(0.33,CCPointMake(0,-1.5))
    local ubmove2 = CCMoveBy:create(1,CCPointMake(0,6))
    local ubmove3 = CCMoveBy:create(0.67,CCPointMake(0,-4.5))
    local ubrot1 = CCRotateTo:create(0.66, 1.5)
    local ubrot2 = CCRotateTo:create(0.66, 0.5)
    local ubrot3 = CCRotateTo:create(0.66, -1)
    local ubarr1 = CCArray:create()
    ubarr1:addObject(ubmove1)
    ubarr1:addObject(ubmove2)
    ubarr1:addObject(ubmove3)
    local ubSeq1 = CCSequence:create(ubarr1)
    local ubarr2 = CCArray:create()
    ubarr2:addObject(ubrot1)
    ubarr2:addObject(ubrot2)
    ubarr2:addObject(ubrot3)
    local ubSeq2 = CCSequence:create(ubarr2)
    local ubaction = CCSpawn:createWithTwoActions(ubSeq1,ubSeq2)
    local ubrep = CCRepeatForever:create(ubaction)
    self.upBoat:runAction(ubrep)

    G_addSp(self.bgLayer,ccp(366.5, 484.5),"ac_sykt_shadow.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(409, 630),"ac_syjt_yt.png",{anchorCcp=ccp(0.5,0.5)})

    self.leftArm = G_addSp(self.bgLayer,ccp(387.5, 544.5),"ac_sykt_lefthand.png",{anchorCcp=ccp(0.887,0)})
    G_addSp(self.bgLayer,ccp(383, 541.5),"ac_sykt_zbz.png",{anchorCcp=ccp(0.5,0.5)})

    self.rightArm = G_addSp(self.bgLayer,ccp(486.5, 710),"ac_sykt_righthand.png",{anchorCcp=ccp(0.014,0.13)})
    local ybrot1 = CCRotateTo:create(1, -3)
    local ybrot2 = CCRotateTo:create(1, 3)
    local ybseq = CCSequence:createWithTwoActions(ybrot1,ybrot2)
    local ybrep = CCRepeatForever:create(ybseq)
    self.rightArm:runAction(ybrep)

    self.rightline = G_addSp(self.bgLayer,ccp(486.5, 780.5),"ac_sykt_rightLine.png",{anchorCcp=ccp(0.02,0.5)})
    local ylrot1 = CCRotateTo:create(1,22)
    local ylrot2 = CCRotateTo:create(1,27)
    local ylsc1 = CCScaleTo:create(1,1)
    local ylsc2 = CCScaleTo:create(1,1.04)
    local ylseq1 = CCSequence:createWithTwoActions(ylrot1,ylrot2)
    local ylseq2 = CCSequence:createWithTwoActions(ylsc1,ylsc2)
    local ylspa = CCSpawn:createWithTwoActions(ylseq1,ylseq2)
    local ylrep = CCRepeatForever:create(ylspa)
    self.rightline:runAction(ylrep)

    G_addSp(self.bgLayer,ccp(383.5, 810),"ac_sykt_sun.png",{anchorCcp=ccp(0.5,0.5)})

    G_addOneEff(self.bgLayer,ccp(400,396),10,"ac_sykt_zzsh1",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
    G_addOneEff(self.bgLayer,ccp(542,496),15,"ac_sykt_zzsh2",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
end

function acSyktDialog:addKtEff()
    local zbrot1 = CCRotateTo:create(1.5, -60)
    local zbDel = CCDelayTime:create(0.66)
    local zbrot2 = CCRotateTo:create(1.84, 0)
    local zbArr = CCArray:create()
    zbArr:addObject(zbrot1)
    zbArr:addObject(zbDel)
    zbArr:addObject(zbrot2)
    local zbseq = CCSequence:create(zbArr)
    self.leftArm:runAction(zbseq)
end

function acSyktDialog:dispose()
    G_rp("public/acSykt/acSykt")
    G_rp("public/acSykt/acSykt2")
end