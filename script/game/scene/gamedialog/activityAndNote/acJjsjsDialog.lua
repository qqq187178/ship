acJjsjsDialog = commonDialog:new()

function acJjsjsDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJjsjs/acJjsjs")
    G_ap("public/acJjsjs/acJjsjs2")
    
   
    return nc
end
function acJjsjsDialog:initTableView()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jjsjs then
            acJjsjsVoApi:updateData(sData.data.jjsjs)
            self:initTitle()
        end
    end
    socketHelper:jjsjs_refresh(callback)
end

function acJjsjsDialog:initTitle()
    self.panelLineBg:setVisible(false)
    local bg = G_addSp_noPlist(self.bgLayer,"public/acJjsjs/acJjsjs_bkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    if G_isIPad(1,2) == 1 then
        bg:setScaleY(880/1056)
    end

    G_addSp(self.bgLayer,ccp(320,G_SH-230),"acJjsjs_banner.png",{anchorCcp=ccp(0.5,0.5),childNum=1})
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    G_addSp(self.bgLayer,ccp(180,G_SH-120),"acJjsjs_time.png",{anchorCcp=ccp(0.5,0.5)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-120),timeStr,20,{anchorCcp=ccp(0.5,0.5)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 7, "ac_jjsjs_info",{anchorCcp=ccp(0.5,0.5)})

    self.taskNode = CCNode:create()
    self.taskNode:setPosition(0,0)
    self.bgLayer:addChild(self.taskNode,2)


    local unlockTq = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- if vo.unlock == 1 then
        --     G_showTipsDialog(getlocal("command_finish_tip"))
        --     do return end
        -- end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsUnlockTqDialog"
        local sd = acJjsjsUnlockTqDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,640),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    self.tqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(545,G_SH-230),"","acJjsjs_tq.png","acJjsjs_tq.png",unlockTq,{anchorCcp=ccp(0.5,0.5),childNum=2})
    self.tqLock = G_addSp(self.bgLayer,ccp(545,G_SH-230),"acJjsjs_lock.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
    if vo.unlock == 0 then
        self.tqBtn:setOpacity(130)
        self.tqLock:setVisible(true)
    else
        self.tqBtn:setOpacity(255)
        self.tqLock:setVisible(false)
    end

    local log = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("展示抽奖记录")
        local cjLog = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.log then
                local record={}
                for k,v in pairs(sData.data.log) do
                    local times1 = 0
                    local times2 = 0
                    local times3 = 0
                    local reward = {}
                    for k1,v1 in pairs(v[2]) do
                        for k2,v2 in pairs(FormatItem(v1[2])) do
                            table.insert(reward,v2)
                        end
                        if v1[3] then
                            table.insert(reward,FormatItem(v1[3])[1])
                        end
                        if v1[1] == 0 then
                            times2 = times2 + 1
                        elseif v1[1] == 5 then
                            times3 = times3 + 1
                        else
                            times1 = times1 + 1
                        end
                    end
                    local color = {G_ColorWhite}
                    local titleS = ""
                    if v[1] == 1 then
                        if times1 == 1 then
                            color={ccc3(75,226,125)}
                            titleS = getlocal("ac_jjsjs_log_res1")
                        elseif times2 == 1 then
                            color={ccc3(249,78,65)}
                            titleS = getlocal("ac_jjsjs_log_res2")
                        else
                            color={ccc3(75,226,125)}
                            titleS = getlocal("ac_jjsjs_log_res3")
                        end
                    elseif v[1] == 10 then
                        titleS = getlocal("ac_jjsjs_log_res4",{times1,times2,times3})
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[3],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10,nil,true)
            end
        end
        socketHelper:jjsjs_report(cjLog)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(580,G_SH-360),"","ac_jjsjs_log.png","ac_jjsjs_log.png",log,{anchorCcp=ccp(0.5,0.5)})

    local rewardView = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsRewardDialog"
        local sd = acJjsjsRewardDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,650),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(580,G_SH-430),"","ac_jjsjs_reward.png","ac_jjsjs_reward.png",rewardView,{anchorCcp=ccp(0.5,0.5)})

    local chooseTarget = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsChooseDialog"
        local sd = acJjsjsChooseDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,680),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,G_SH-440),"","acJjsjs_select.png","acJjsjs_select.png",chooseTarget,{anchorCcp=ccp(0.5,0.5),childNum=6})

    local baodi = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsBaodiDialog"
        local sd = acJjsjsBaodiDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,400),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(90,G_SH-390),"","acJjsjs_jjbg.png","acJjsjs_jjbg.png",baodi,{anchorCcp=ccp(0.5,0.5)})

    self.curbaodi = vo.bdTimes
    local totalbaodi = cfg.sadNum

    G_addSp(self.bgLayer,ccp(90,G_SH-390),"acJjsjs_jdbg.png",{anchorCcp=ccp(0.5,0.5)})

    local anchorTb = {
        ccp(0.5,0.5),
        ccp(0.5,0.5)
    }
    for i=1,totalbaodi,1 do
        self["jd"..i] = G_addSp(self.bgLayer,ccp(90,G_SH-390),"acJjsjs_jd"..i..".png",{anchorCcp=anchorTb[i]})
        if self.curbaodi < i then
            self["jd"..i]:setVisible(false)
        end
    end

    G_addSp(self.bgLayer,ccp(90,G_SH-440),"acJjsjs_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.baodiLb = G_addLb(self.bgLayer,ccp(90,G_SH-440),self.curbaodi.."/"..totalbaodi,20,{anchorCcp=ccp(0.5,0.5)})

    if vo.choose and vo.choose ~= 0 then
        local bdItem = FormatItem(cfg.bp1,nil,true)[vo.choose]
        self.baodiItem = G_addItem(self.bgLayer,self.layerNum,ccp(90,G_SH-390),70,bdItem,{anchorCcp=ccp(0.5,0.5),childNum=5})
    else
        G_addSp(self.bgLayer,ccp(90,G_SH-390),"ac_jjsjs_wenhao.png",{anchorCcp=ccp(0.5,0.5)})
    end

    self:initPaper()

    self.curCjj = vo.p1
    self.tenNeed = 10
    self.gemNeed1 = cfg.gemCost
    self.gemNeed10 = cfg.gemCost10
    if vo.unlock == 1 then
        self.tenNeed = 9
        -- self.gemNeed1 = math.ceil(cfg.gemCost * 0.9)
        self.gemNeed10 = math.ceil(cfg.gemCost10 * 0.9)
    end

    local danchou = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if vo.choose == nil or vo.choose == 0 then
            G_showTipsDialog(getlocal("ac_jjsjs_swxzmb"))
            do return end
        end

        if self.curCjj == 0 and playerVoApi:getGems() < self.gemNeed1 and vo.free == 1 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,4)
            do return end
        end

        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret == true and sData.data.jjsjs then
                if self.curCjj == 0 and vo.free == 1 then
                    playerVoApi:setGems(playerVoApi:getGems()-self.gemNeed1)
                end
                acJjsjsVoApi:updateData(sData.data.jjsjs)
                local result = sData.data.jjsjs.client
                print("本次抽奖结果:"..result[1][1])
                G_dayin(result)
                self:showCjAnim(result,FormatItem(sData.data.jjsjs.reward))
                self.curCjj = vo.p1
                self:refreshLabel()
                self.curbaodi = vo.bdTimes
                self.baodiLb:setString(self.curbaodi.."/"..totalbaodi)
                -- if sData.data.jjsjs.reward then
                --     FormatItem2(sData.data.jjsjs.reward,true,true)
                -- end
                -- self:refreshPaper()
                self:refreshBaodi()
                G_dadian2("ac_jjsjs_danchou",1)
            end
        end
        if self.curCjj == 0 and vo.free == 1 then
            local request = function()
                socketHelper:jjsjs_lottery(1,cb)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),request,getlocal("dialog_title_prompt"),getlocal("ac_jjsjs_costgem",{self.gemNeed1,1}),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
        else
            socketHelper:jjsjs_lottery(1,cb)
        end
        
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,70),"","BigBtnGreen.png","BigBtnGreen.png",danchou,{anchorCcp=ccp(0.5,0.5)})

    local slc = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if vo.choose == nil or vo.choose == 0 then
            G_showTipsDialog(getlocal("ac_jjsjs_swxzmb"))
            do return end
        end

        if vo.free == 0 then
            G_showTipsDialog(getlocal("ac_jjsjs_qxsymfcs"))
            do return end
        end

        if self.curCjj < self.tenNeed and playerVoApi:getGems() < self.gemNeed1 * (self.tenNeed-self.curCjj) then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,4)
            do return end
        end

        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret == true and sData.data.jjsjs then
                if self.curCjj == 0 then
                    playerVoApi:setGems(playerVoApi:getGems()-self.gemNeed10)
                elseif self.curCjj < self.tenNeed then
                    playerVoApi:setGems(playerVoApi:getGems()-self.gemNeed1 * (self.tenNeed-self.curCjj))
                end
                acJjsjsVoApi:updateData(sData.data.jjsjs)
                local result = sData.data.jjsjs.client
                local rewardList = {}
                for i=1,10,1 do
                    table.insert(rewardList,FormatItem(result[i][2])[1])
                    print("本次抽奖结果:"..result[i][1])
                end
                if sData.data.jjsjs.ereward then
                    table.insert(rewardList,FormatItem(sData.data.jjsjs.ereward)[1])
                end
                G_dayin(result)
                self:showCjAnim(result,rewardList)
                self.curCjj = vo.p1
                self:refreshLabel()
                self.curbaodi = vo.bdTimes
                self.baodiLb:setString(self.curbaodi.."/"..totalbaodi)
                -- if sData.data.jjsjs.reward then
                --     FormatItem2(sData.data.jjsjs.reward,true,true)
                -- end
                -- self:refreshPaper()
                self:refreshBaodi()
                G_dadian2("ac_jjsjs_shilianchou",1)
            end
        end
        if self.curCjj < self.tenNeed then
            local request = function()
                socketHelper:jjsjs_lottery(10,cb)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),request,getlocal("dialog_title_prompt"),getlocal("ac_jjsjs_costgem",{self.gemNeed1 * (self.tenNeed-self.curCjj),10}),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
        else
            socketHelper:jjsjs_lottery(10,cb)
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(480,70),"","BtnRecharge.png","BtnRecharge.png",slc,{anchorCcp=ccp(0.5,0.5)})

    self.item1 = G_addItem(self.bgLayer,self.layerNum,ccp(120,120),40,FormatItem(cfg.taskReward)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.diamond1 = G_addSp(self.bgLayer,ccp(120,120),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.pNumLb1 = G_addLb(self.bgLayer,ccp(150,120),self.curCjj.."/1",20,{anchorCcp=ccp(0,0.5)})
    if self.curCjj < 1 then
        self.pNumLb1:setString(FormatNumber(playerVoApi:getGems()).."/"..self.gemNeed1)
        -- self.pNumLb1:setColor(G_ColorRed)
        self.diamond1:setVisible(true)
        self.item1:setVisible(false)
        if playerVoApi:getGems() < self.gemNeed1 then
            self.pNumLb1:setColor(G_ColorRed)
        end
    else
        self.pNumLb1:setColor(G_ColorWhite)
        self.diamond1:setVisible(false)
        self.item1:setVisible(true)
    end

    if vo.free == 0 then
        self.item1:setVisible(false)
        self.pNumLb1:setString(getlocal("activity_equipSearch_free_btn"))
        self.pNumLb1:setColor(G_ColorGreenNew)
    end
    
    self.item2 = G_addItem(self.bgLayer,self.layerNum,ccp(440,120),40,FormatItem(cfg.taskReward)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.diamond2 = G_addSp(self.bgLayer,ccp(440,120),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.pNumLb2 = G_addLb(self.bgLayer,ccp(470,120),self.curCjj.."/"..self.tenNeed,20,{anchorCcp=ccp(0,0.5)})

    if self.curCjj < self.tenNeed then
        self.pNumLb2:setString(FormatNumber(playerVoApi:getGems()).."/"..self.gemNeed1 * (self.tenNeed-self.curCjj))
        -- self.pNumLb2:setColor(G_ColorRed)
        self.diamond2:setVisible(true)
        self.item2:setVisible(false)
        if playerVoApi:getGems() < self.gemNeed1 * (self.tenNeed-self.curCjj) then
            self.pNumLb2:setColor(G_ColorRed)
        end
    else
        self.pNumLb2:setColor(G_ColorWhite)
        self.diamond2:setVisible(false)
        self.item2:setVisible(true)
    end
    G_addWrapLb(self.bgLayer,ccp(160,70),getlocal("ac_jjsjs_danchou"),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addWrapLb(self.bgLayer,ccp(480,70),getlocal("ac_jjsjs_slc"),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    self:initTask()
    G_addWrapLb(self.bgLayer,ccp(320,20),getlocal("ac_jjsjs_lxcq"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(227,139,105)})
end

function acJjsjsDialog:initTask()
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    self.taskNode:removeAllChildrenWithCleanup(true)
    
    G_addItem(self.taskNode,self.layerNum,ccp(90,G_SH-230),100,FormatItem(cfg.taskReward)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    G_addWrapLb(self.taskNode,ccp(150,G_SH-190),getlocal("ac_jjsjs_taskName",{vo.charged - cfg.gemTask * vo.lqTimes,cfg.gemTask}),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})
    G_addLb(self.taskNode,ccp(150,G_SH-220),getlocal("ac_jjsjs_taskGet",{math.floor(vo.charged / cfg.gemTask) - vo.lqTimes}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local getTaskReward = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret == true and sData.data.jjsjs then
                acJjsjsVoApi:updateData(sData.data.jjsjs)
                self:initTask()
                self.curCjj = vo.p1
                self:refreshLabel()
                if sData.data.jjsjs.reward then
                    FormatItem2(sData.data.jjsjs.reward,nil,true)
                end
            end
        end
        socketHelper:jjsjs_task(cb)
    end

    self.taskBtn = G_addBtn(self.taskNode,self.layerNum,ccp(210,G_SH-260),getlocal("daily_scene_get"),"newUI_btn6.png","newUI_btn6.png",getTaskReward,{anchorCcp=ccp(0.5,0.5)})
    self.taskBtn:setScaleX(120/self.taskBtn:getContentSize().width)
    self.taskBtn:setScaleY(40/self.taskBtn:getContentSize().height)
    if vo.lqTimes >= math.floor(vo.charged / cfg.gemTask) then
        self.taskBtn:setEnabled(false)
    end
end

function acJjsjsDialog:initPaper()
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    
    local type = cfg.picture
    -- self.furnBg = G_addSp(self.bgLayer,ccp(340,458),"ac_jjsjs_bg"..type..".png",{anchorCcp=ccp(0.5,0.5)})
    self.furnBg = CCNode:create()
    self.furnBg:setPosition(130,275)
    if G_isIPad(1,2) == 1 then
        self.furnBg:setPosition(130,175)
    end
    self.bgLayer:addChild(self.furnBg)
    self.sp = {}
    self.bg = {}
    local posTb = {
        ccp(278.5, 436.5),
        ccp(261.5, 286.5),
        ccp(203, 255.5),
        ccp(182, 67.5),
        ccp(176.5, 159.5),
    }
    for i=1,cfg.maxTimes,1 do
        self.bg[i] = G_addSp(self.furnBg,posTb[i],"ac_jjsjs_bg"..type.."_"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        self.sp[i] = G_addSp(self.furnBg,posTb[i],"ac_jjsjs_sp"..type.."_"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        if vo.dl[i] == 0 then
            self.sp[i]:setOpacity(0)
            self.bg[i]:setOpacity(255)
        else
            self.sp[i]:setOpacity(255)
            self.bg[i]:setOpacity(0)
        end
    end
end

function acJjsjsDialog:refreshPaper()
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    G_dayin(vo.dl)
    for i=1,cfg.maxTimes,1 do
        if vo.dl[i] == 0 then
            self.sp[i]:setOpacity(0)
            self.bg[i]:setOpacity(255)
        else
            self.sp[i]:setOpacity(255)
            self.bg[i]:setOpacity(0)
        end
    end
end

function acJjsjsDialog:refreshBaodi()
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    
    self.curbaodi = vo.bdTimes
    local totalbaodi = cfg.sadNum

    self.baodiLb:setString(self.curbaodi.."/"..totalbaodi)

    if self.baodiItem then
        self.baodiItem:removeFromParentAndCleanup(true)
    end

    local bdItem = FormatItem(cfg.bp1,nil,true)[vo.choose]
    self.baodiItem = G_addItem(self.bgLayer,self.layerNum,ccp(90,G_SH-390),70,bdItem,{anchorCcp=ccp(0.5,0.5),childNum=5})

    for i=1,totalbaodi,1 do
        if self.curbaodi < i then
            self["jd"..i]:setVisible(false)
        else
            self["jd"..i]:setVisible(true)
        end
    end
end

function acJjsjsDialog:showCjAnim(result,reward)
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    local stopAction = function()
        print("跳过动画")
        self.animLayer:stopAllActions()
        self.animLayer:removeFromParentAndCleanup(true)
        self.furnBg:stopAllActions()
        self.bgLayer:stopAllActions()
        for i=1,cfg.maxTimes,1 do
            self.bg[i]:stopAllActions()
            self.sp[i]:stopAllActions()
        end
        if reward then
            G_showRewardTip(reward,true,nil,nil,nil,self.bgLayer)
        end
        self:refreshPaper()
    end
    self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=stopAction,layerNum=self.layerNum+1,touchNum=10})

    if G_isIPad(1,2) == 1 then
        self.animLayer:setPosition(0,-100)
    end

    local animArr = CCArray:create()
    local delay = 0.1
    if #result == 10 then
        delay = 0.05
    end
    for k,v in pairs(result) do
        local oneLottery = function()
            local res = v[1]
            local part = v[4]
            local handArr = CCArray:create()
            local hand,move1,move2,move3,move4,fade
            if part == 1 then
                local initPos = ccp(810,711)
                if #result == 10 then
                    initPos = ccp(545,756)
                end
                hand = G_addOneEff(self.animLayer,initPos,15,"ac_jjsjs_handEff",{anchorCcp=ccp(0.5,0.5),isOne=true,delay=delay,isblend=false})
                if #result == 10 then
                    move1 = CCMoveTo:create(0.01,ccp(545,756))
                    move2 = CCMoveTo:create(0.08,ccp(540,632))
                    move3 = CCMoveTo:create(0.08,ccp(585,646))
                    move4 = CCMoveTo:create(0.08,ccp(635,701))
                    fade = CCFadeTo:create(0.08,0)
                else
                    move1 = CCMoveTo:create(0.33,ccp(545,756))
                    move2 = CCMoveTo:create(0.17,ccp(540,632))
                    move3 = CCMoveTo:create(0.17,ccp(585,646))
                    move4 = CCMoveTo:create(0.17,ccp(635,701))
                    fade = CCFadeTo:create(0.16,0)
                end
            elseif part == 2 then
                local initPos = ccp(820,531)
                if #result == 10 then
                    initPos = ccp(530,676)
                end
                hand = G_addOneEff(self.animLayer,ccp(820,531),15,"ac_jjsjs_handEff",{anchorCcp=ccp(0.5,0.5),isOne=true,delay=delay,isblend=false})
                if #result == 10 then
                    move1 = CCMoveTo:create(0.01,ccp(530,676))
                    move2 = CCMoveTo:create(0.16,ccp(600,378))
                    move3 = CCMoveTo:create(0.08,ccp(500,486))
                    move4 = CCMoveTo:create(0.08,ccp(615,611))
                    fade = CCFadeTo:create(0.08,0)
                else
                    move1 = CCMoveTo:create(0.33,ccp(530,676))
                    move2 = CCMoveTo:create(0.33,ccp(600,378))
                    move3 = CCMoveTo:create(0.17,ccp(500,486))
                    move4 = CCMoveTo:create(0.17,ccp(615,611))
                    fade = CCFadeTo:create(0.16,0)
                end
            elseif part == 3 then
                local initPos = ccp(810,516)
                if #result == 10 then
                    initPos = ccp(495,571)
                end
                hand = G_addOneEff(self.animLayer,ccp(810,516),15,"ac_jjsjs_handEff",{anchorCcp=ccp(0.5,0.5),isOne=true,delay=delay,isblend=false})
                if #result == 10 then
                    move1 = CCMoveTo:create(0.01,ccp(495,571))
                    move2 = CCMoveTo:create(0.16,ccp(328,401))
                    move3 = CCMoveTo:create(0.08,ccp(512,511))
                    move4 = CCMoveTo:create(0.08,ccp(638,506))
                    fade = CCFadeTo:create(0.08,0)
                else
                    move1 = CCMoveTo:create(0.33,ccp(495,571))
                    move2 = CCMoveTo:create(0.33,ccp(328,401))
                    move3 = CCMoveTo:create(0.17,ccp(512,511))
                    move4 = CCMoveTo:create(0.17,ccp(638,506))
                    fade = CCFadeTo:create(0.16,0)
                end
            elseif part == 4 then
                local initPos = ccp(820,406)
                if #result == 10 then
                    initPos = ccp(430,416)
                end
                hand = G_addOneEff(self.animLayer,ccp(820,406),15,"ac_jjsjs_handEff",{anchorCcp=ccp(0.5,0.5),isOne=true,delay=delay,isblend=false})
                if #result == 10 then
                    move1 = CCMoveTo:create(0.01,ccp(430,416))
                    move2 = CCMoveTo:create(0.16,ccp(370,211))
                    move3 = CCMoveTo:create(0.08,ccp(490,331))
                    move4 = CCMoveTo:create(0.08,ccp(560,306))
                    fade = CCFadeTo:create(0.08,0)
                else
                    move1 = CCMoveTo:create(0.33,ccp(430,416))
                    move2 = CCMoveTo:create(0.33,ccp(370,211))
                    move3 = CCMoveTo:create(0.17,ccp(490,331))
                    move4 = CCMoveTo:create(0.17,ccp(560,306))
                    fade = CCFadeTo:create(0.16,0)
                end
            elseif part == 5 then
                local initPos = ccp(820,476)
                if #result == 10 then
                    initPos = ccp(480,491)
                end
                hand = G_addOneEff(self.animLayer,ccp(820,476),15,"ac_jjsjs_handEff",{anchorCcp=ccp(0.5,0.5),isOne=true,delay=delay,isblend=false})
                if #result == 10 then
                    move1 = CCMoveTo:create(0.01,ccp(480,491))
                    move2 = CCMoveTo:create(0.16,ccp(290,321))
                    move3 = CCMoveTo:create(0.08,ccp(465,411))
                    move4 = CCMoveTo:create(0.08,ccp(640,396))
                    fade = CCFadeTo:create(0.08,0)
                else
                    move1 = CCMoveTo:create(0.33,ccp(480,491))
                    move2 = CCMoveTo:create(0.33,ccp(290,321))
                    move3 = CCMoveTo:create(0.17,ccp(465,411))
                    move4 = CCMoveTo:create(0.17,ccp(640,396))
                    fade = CCFadeTo:create(0.16,0)
                end
            end
            handArr:addObject(move1)
            handArr:addObject(move2)
            handArr:addObject(move3)
            handArr:addObject(move4)
            handArr:addObject(fade)
            local seq1 = CCSequence:create(handArr)
            local delayTime = CCDelayTime:create(0.33)
            local partFunc = CCCallFunc:create(function ()
                if res == 0 then
                    local playTb = {1,2,3,4,5,5,4,3,2,1}
                    G_addOneEff(self.animLayer,ccp(0,0),10,"ac_jjsjs_pEff"..part.."_",{anchorCcp=ccp(0,0),isOne=true,playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=delay,callBack=function ()
                        for i=1,cfg.maxTimes,1 do
                            if self.sp[i] then
                                if #result == 10 then
                                    self.bg[i]:setOpacity(255)
                                    self.sp[i]:runAction(CCFadeTo:create(0.25,0))
                                else
                                    self.bg[i]:setOpacity(255)
                                    self.sp[i]:runAction(CCFadeTo:create(0.5,0))
                                end
                            end
                        end
                    end})
                elseif res == 5 then
                    local playTb = {1,2,3,4,5,6,7,8,8,8}
                    G_addOneEff(self.animLayer,ccp(0,0),10,"ac_jjsjs_pEff"..part.."_",{anchorCcp=ccp(0,0),isOne=true,playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=delay,callBack=function ()
                        if #result == 10 then
                            self.sp[part]:runAction(CCFadeTo:create(0.25,255))
                        else
                            self.sp[part]:runAction(CCFadeTo:create(0.5,255))
                        end
                        local playTb2 = {1,2,3,4,5,6,7,8,8,8,8,8,8,8}
                        G_addOneEff(self.animLayer,ccp(0,0),14,"ac_jjsjs_allEff",{anchorCcp=ccp(0,0),scale=2,isOne=true,playTb=playTb2,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=delay,callBack=function ()
                            for i=1,cfg.maxTimes,1 do
                                if self.sp[i] then
                                    self.bg[i]:setOpacity(255)
                                    self.sp[i]:setOpacity(0)
                                end
                            end
                        end})
                    end})
                else
                    local playTb = {1,2,3,4,5,6,7,8,8,8}
                    G_addOneEff(self.animLayer,ccp(0,0),10,"ac_jjsjs_pEff"..part.."_",{anchorCcp=ccp(0,0),isOne=true,playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=delay,callBack=function ()
                        if #result == 10 then
                            self.bg[part]:runAction(CCFadeTo:create(0.25,0))
                            self.sp[part]:runAction(CCFadeTo:create(0.25,255))
                        else
                            self.bg[part]:runAction(CCFadeTo:create(0.5,0))
                            self.sp[part]:runAction(CCFadeTo:create(0.5,255))
                        end
                    end})
                end
            end)
            local seq2 = CCSequence:createWithTwoActions(delayTime,partFunc)
            local spawn = CCSpawn:createWithTwoActions(seq1,seq2)
            hand:runAction(spawn)
        end
        local func1 = CCCallFunc:create(oneLottery)
        local delay = CCDelayTime:create(3)
        if #result == 10 then
            delay = CCDelayTime:create(1.2)
        end
        if v[1] == 5 then
            delay = CCDelayTime:create(4)
        end
        local seq0 = CCSequence:createWithTwoActions(func1,delay)
        animArr:addObject(seq0)
    end
    local stopAnim = CCCallFunc:create(function ()
        print("结束动画")
        self.animLayer:stopAllActions()
        self.animLayer:removeFromParentAndCleanup(true)
        self.furnBg:stopAllActions()
        self.bgLayer:stopAllActions()
        for i=1,cfg.maxTimes,1 do
            self.bg[i]:stopAllActions()
            self.sp[i]:stopAllActions()
        end
        if reward then
            G_showRewardTip(reward,true,nil,nil,nil,self.bgLayer)
        end
        self:refreshPaper()
    end)
    animArr:addObject(stopAnim)
    local finalSeq = CCSequence:create(animArr)
    self.bgLayer:runAction(finalSeq)
end

function acJjsjsDialog:refreshLabel()
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    self.pNumLb1:setString(self.curCjj.."/1")
    if self.curCjj < 1 then
        self.pNumLb1:setString(FormatNumber(playerVoApi:getGems()).."/"..self.gemNeed1)
        -- self.pNumLb1:setColor(G_ColorRed)
        self.diamond1:setVisible(true)
        self.item1:setVisible(false)
        if playerVoApi:getGems() < self.gemNeed1 then
            self.pNumLb1:setColor(G_ColorRed)
        end
    else
        self.pNumLb1:setColor(G_ColorWhite)
        self.diamond1:setVisible(false)
        self.item1:setVisible(true)
    end

    if vo.free == 0 then
        self.item1:setVisible(false)
        self.pNumLb1:setString(getlocal("activity_equipSearch_free_btn"))
        self.pNumLb1:setColor(G_ColorGreenNew)
    end

    self.pNumLb2:setString(self.curCjj.."/"..self.tenNeed)
    print(self.gemNeed1)
    print(self.tenNeed)
    print(self.curCjj)
    if self.curCjj < self.tenNeed then
        self.pNumLb2:setString(FormatNumber(playerVoApi:getGems()).."/"..self.gemNeed1 * (self.tenNeed-self.curCjj))
        -- self.pNumLb2:setColor(G_ColorRed)
        self.diamond2:setVisible(true)
        self.item2:setVisible(false)
        if playerVoApi:getGems() < self.gemNeed1 * (self.tenNeed-self.curCjj) then
            self.pNumLb2:setColor(G_ColorRed)
        end
    else
        self.pNumLb2:setColor(G_ColorWhite)
        self.diamond2:setVisible(false)
        self.item2:setVisible(true)
    end
end

function acJjsjsDialog:dispose()
    G_rp("public/acJjsjs/acJjsjs")
    G_rp("public/acJjsjs/acJjsjs2")
    
end