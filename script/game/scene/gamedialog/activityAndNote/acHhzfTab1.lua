acHhzfTab1=commonDialog:new()

function acHhzfTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.ranks = nil
    return nc
end

function acHhzfTab1:dispose()
    self.ranks = nil
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acHhzfTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent 

    self:initTableView()

    return self.bgLayer
end

function acHhzfTab1:initTableView()
    local vo = acHhzfVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/ac_hhzf_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local t1,t2=G_addAcTime(self.bgLayer, vo.st, vo.acEt-86400, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=3, fsize=22})
    t2:setColor(G_ColorWhite)
    local sx = G_SW*0.5 - (G_getW(t1)+G_getW(t2))*0.5
    t1:setPositionX(sx)
    t2:setPositionX(sx+G_getW(t1)+5)
    local t1,t2=G_addAcTime(self.bgLayer, vo.acEt-86400, vo.acEt, ccp(G_SW*0.5, G_SH - 185), {anchorCcp=ccp(0.5,1), type=5, fsize=22, showStr=getlocal("ac_wsjkh_time_lb3")})
    t2:setColor(G_ColorWhite)
    local sx = G_SW*0.5 - (G_getW(t1)+G_getW(t2))*0.5
    t1:setPositionX(sx)
    t2:setPositionX(sx+G_getW(t1)+5)

    -- local paramTb = {{},{},{},{},{},{vo.acCfg.rankLimit}}
    -- G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-180), 6, "activity_hhzf_info",{touchNum=9, scale=1, paramTb=paramTb})

    -- 帮助
    local backBtn = G_addSp(self.bgLayer, ccp(G_SW - 35, G_SH-180), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=3, callFun=function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfInfoSD"
        local td = acHhzfInfoSD:new()
        local titleStr = getlocal("ac_hhzf_fight_btn_zn")
        local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 680}
        td:init(params)
    end})

    G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-250), "ac_hhzf_desc_bkg.png", CCRect(320, 42, 1, 1), CCSizeMake(G_SW-60, 80), {anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addWrapLb(self.bgLayer, ccp(40, G_SH-250), getlocal("ac_hhzf_main_ui_desc1"), G_getLS(20,18), G_SW-80, {anchorCcp=ccp(0, 0.5),lbType="center"})

    -- 奖励预览
    local function rankFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfRankSD"
        local sDialog = acHhzfRankSD:new()
        sDialog:init(self.layerNum + 1)
    end
    local btnX = 50
    local btnY = G_SH-380
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnX,btnY), "", "ac_hhzf_btn_reward.png", "ac_hhzf_btn_reward.png", rankFun, {anchorCcp=ccp(0.5,0), touchNum=4})
    local btnLbSp = G_addSp(self.bgLayer, ccp(btnX, btnY), "ac_hhzf_btn_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(btnLbSp, ccp(0, G_getH(btnLbSp)*0.5), getlocal("ac_hhzf_btn_lb_reward"), G_getLS(20,18), G_getW(btnLbSp), {anchorCcp=ccp(0, 0.5),lbType="center"})

    -- 技能
    local function skillFun()
        acHhzfVoApi:showSetSkill(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-btnX,btnY), "", "ac_hhzf_btn_skill.png", "ac_hhzf_btn_skill.png", skillFun, {anchorCcp=ccp(0.5,0), touchNum=4})
    local btnLbSp = G_addSp(self.bgLayer, ccp(G_SW-btnX, btnY), "ac_hhzf_btn_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(btnLbSp, ccp(0, G_getH(btnLbSp)*0.5), getlocal("ac_hhzf_btn_lb_skill"), G_getLS(20,18), G_getW(btnLbSp), {anchorCcp=ccp(0, 0.5),lbType="center"})

    -- 任务
    btnY = btnY - 100
    local function taskFun()
        acHhzfVoApi:showTaskSD(self.layerNum+1)
    end
    local taskBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(btnX,btnY), "", "ac_hhzf_btn_task.png", "ac_hhzf_btn_task.png", taskFun, {anchorCcp=ccp(0.5,0), touchNum=4})
    local btnLbSp = G_addSp(self.bgLayer, ccp(btnX, btnY), "ac_hhzf_btn_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(btnLbSp, ccp(0, G_getH(btnLbSp)*0.5), getlocal("ac_hhzf_btn_lb_task"), G_getLS(20,18), G_getW(btnLbSp), {anchorCcp=ccp(0, 0.5),lbType="center"})
    self.redSp_task = G_addSp(self.bgLayer, ccp(btnX+36, btnY+70), "IconTip.png", {anchorCcp=ccp(1,1), childNum=5})
    self.redSp_task:setVisible(false)

    -- 记录
    local function logFun()
        self:getLogFun(function()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfLogSD"
            local sDialog = acHhzfLogSD:new()
            sDialog:init(self.layerNum+1, self.ranks)
        end)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-btnX,btnY), "", "ac_hhzf_btn_log.png", "ac_hhzf_btn_log.png", logFun, {anchorCcp=ccp(0.5,0), touchNum=4})
    local btnLbSp = G_addSp(self.bgLayer, ccp(G_SW-btnX, btnY), "ac_hhzf_btn_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(btnLbSp, ccp(0, G_getH(btnLbSp)*0.5), getlocal("ac_hhzf_btn_lb_log"), G_getLS(20,18), G_getW(btnLbSp), {anchorCcp=ccp(0, 0.5),lbType="center"})
    self.redSp_log = G_addSp(self.bgLayer, ccp(G_SW-btnX+36, btnY+70), "IconTip.png", {anchorCcp=ccp(1,1), childNum=5})
    self.redSp_log:setVisible(false)

    -- 设置部队
    btnY = btnY - 100
    local function troopsFun()
        acHhzfVoApi:showSetTroops(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-btnX,btnY), "", "ac_hhzf_btn_troops.png", "ac_hhzf_btn_troops.png", troopsFun, {anchorCcp=ccp(0.5,0), touchNum=4})
    local btnLbSp = G_addSp(self.bgLayer, ccp(G_SW-btnX, btnY), "ac_hhzf_btn_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(btnLbSp, ccp(0, G_getH(btnLbSp)*0.5), getlocal("ac_hhzf_btn_lb_troops"), G_getLS(20,18), G_getW(btnLbSp), {anchorCcp=ccp(0, 0.5),lbType="center"})

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function() print("mask") end);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8);
    self.touchDialogBg=touchDialogBg

    -- 上部时间信息
    G_addSp(self.bgLayer, ccp(G_SW*0.5,0), "ac_hhzf_bkg2.png", {anchorCcp=ccp(0.5,0), childNum=1})
    G_addWrapLb(self.bgLayer, ccp(10, 190), getlocal("ac_hhzf_main_ui_desc3"), G_getLS(20,18), G_SW-20, {anchorCcp=ccp(0, 0.5),lbType="center"})
    local sy = 366
    G_addSp(self.bgLayer, ccp(G_SW*0.5,sy), "ac_hhzf_btn_bkg3.png", {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.bgLayer, ccp(20, sy), getlocal("ac_hhzf_main_ui_desc2"), G_getLS(25,22), G_SW-40, {anchorCcp=ccp(0, 0.5),lbType="center"})
    sy = sy - 80
    self.tipsLb = G_addWrapLb(self.bgLayer, ccp(20, sy), "", G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
    sy = sy - 36
    G_addSp(self.bgLayer, ccp(G_SW*0.5,sy), "ac_hhzf_bkg_time.png", {anchorCcp=ccp(0.5,0.5)})
    self.timeLb = G_addLb(self.bgLayer, ccp(G_SW*0.5, sy), "", 26, {anchorCcp=ccp(0.5, 0.5),lbType="center", fColor=ccc3(101,227,254)})

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, 211),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,5)

    -- self:getLogFun(nil, true)
end

function acHhzfTab1:setRanks(ranks)
    self.ranks = ranks
end

function acHhzfTab1:getLogFun(callFun, hideTrips)
    local vo = acHhzfVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            acHhzfVoApi:updateSpecialData(sData.data)
            self.ranks = sData.data.ranks
            if callFun then
                callFun()
            end
        end
    end
    local stateNum = acHhzfVoApi:curFightState()
    if vo.rids==nil or SizeOfTable(vo.rids)==0 or (SizeOfTable(vo.rids)==1 and stateNum and stateNum>0 and stateNum<5) then
        if hideTrips then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("platWar_noRecord"),30)
        end
    else
        socketHelper:seawar_rank(realSwitchSubTab)
    end
end

function acHhzfTab1:tick()
    if self.tipsLb==nil or self.timeLb==nil then
        return
    end
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local str1 = ""
    local str2 = "--:--:--"
    local timeNum
    local fightState = acHhzfVoApi:curFightState()
    local todayTimeZero = G_getWeeTs(base.serverTime)
    if fightState==7 then  --活动已结束
        str1 = getlocal("ac_hhzf_main_ui_fight_lb21")
    elseif fightState==0 or fightState==4 then --未报名
        str1 = getlocal("ac_hhzf_main_ui_fight_lb22")
        timeNum = todayTimeZero + cfg.openTime[#cfg.openTime]-cfg.signupDeadline
    elseif fightState==1 then --距离匹配结束
        str1 = getlocal("ac_hhzf_main_ui_fight_lb23")
        timeNum = vo.ast
    elseif fightState==2 then --距离战斗结束
        str1 = getlocal("ac_hhzf_main_ui_fight_lb25")
        timeNum = vo.ast+cfg.duration
    elseif fightState==3 then --距离战斗结束
        str1 = getlocal("ac_hhzf_main_ui_fight_lb25")
        timeNum = vo.ast + cfg.duration
    elseif fightState==5 or fightState==6 then --已结束
        str1 = getlocal("ac_hhzf_main_ui_fight_lb26")
        timeNum = G_getWeeTs(base.serverTime)+24*3600
    end
    if timeNum then
        str2 = G_formatActiveDate(timeNum-base.serverTime)
    end
    self.tipsLb:setString(str1)
    self.timeLb:setString(str2)
    if self.fightState ~= fightState then
        self:updateUI()
    end

    -- 任务红点
    local taskList = cfg.taskList
    local curNum = vo.point or 0
    local isShow = false
    for k,v in pairs(taskList) do
        local needNum = v.n
        local isDrawed = k<=vo.tr
        if isDrawed==false and curNum>=needNum then
            isShow = true
        end
    end
    local setStr = isShow and "1" or "0"
    local tipT = G_getCache("ac_hhzf_task_redTip")
    if tipT~=setStr then
        G_setCache("ac_hhzf_task_redTip", setStr)
    end
    self.redSp_task:setVisible(isShow)

    -- 战斗记录红点
    if self.ranks then
        local ranks = acHhzfVoApi:checkLogData(self.ranks)
        if SizeOfTable(ranks)>0 then
            local isShow = false
            for k,v in pairs(ranks) do
                local hasReward = v.myRank>0
                local canDraw = k>tonumber(vo.r or 0)*2
                if hasReward == true and canDraw==true then
                    isShow = true
                end
            end
            local setStr = isShow and "1" or "0"
            local tipT = G_getCache("ac_hhzf_log_redTip")
            if tipT~=setStr then
                G_setCache("ac_hhzf_log_redTip", setStr)
            end
            self.redSp_log:setVisible(isShow)
        end
    end
end

function acHhzfTab1:updateUI()
    local acVo = acHhzfVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
end

function acHhzfTab1:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, 211)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acHhzfVoApi:getAcVo()
        local cfg = acHhzfVoApi:getCfg()
        local fightState = acHhzfVoApi:curFightState()
        self.fightState = fightState
        -- 报名
        local function baoMingFun(tag)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfJoinSD"
            local sDialog = acHhzfJoinSD:new()
            sDialog:init(self.layerNum + 1, tag==1, function() self:updateUI() end)
        end

        -- 底部战场信息
        local sy = 130
        if fightState==7 then --活动已结束
            G_addWrapLb(cell, ccp(20, sy), getlocal("ac_hhzf_main_ui_fight_state7", {cfg.joinLimit}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(227,139,105)})
        elseif fightState==0 then --未报名
            G_addWrapLb(cell, ccp(20, sy), getlocal("ac_hhzf_main_ui_fight_state0", {cfg.joinLimit}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(227,139,105)})
        else
            local bkgStr = "ac_hhzf_sate_3.png"
            local lbColor = G_ColorGray
            local sx = 20
            for i=1,5 do
                -- local sx = 80+(i-1)*120
                local lbW = 100
                local lbH = 40
                if i==1 then
                    if fightState==4 then
                        bkgStr = "ac_hhzf_sate_2.png"
                        lbColor = ccc3(243,209,92)
                    end
                elseif i==2 then
                    if fightState==1 then
                        bkgStr = "ac_hhzf_sate_2.png"
                        lbColor = ccc3(243,209,92)
                    elseif fightState==4 then
                        lbColor = G_ColorWhite
                        bkgStr = "ac_hhzf_sate_1.png"
                    end
                elseif i==3 then
                    if fightState==2 then
                        bkgStr = "ac_hhzf_sate_2.png"
                        lbColor = ccc3(243,209,92)
                    elseif fightState==4 or fightState==1 then
                        bkgStr = "ac_hhzf_sate_1.png"
                        lbColor = G_ColorWhite
                    end
                elseif i==4 then
                    if fightState==3 then
                        bkgStr = "ac_hhzf_sate_2.png"
                        lbColor = ccc3(243,209,92)
                    elseif fightState==4 or fightState==1 or fightState==2 then
                        bkgStr = "ac_hhzf_sate_1.png"
                        lbColor = G_ColorWhite
                    end
                elseif i==5 then
                    if fightState==5 or fightState==6 then
                        bkgStr = "ac_hhzf_sate_2.png"
                        lbColor = ccc3(243,209,92)
                    elseif fightState==4 or fightState==1 or fightState==2 or fightState==3 then
                        bkgStr = "ac_hhzf_sate_1.png"
                        lbColor = G_ColorWhite
                    end
                end
                sx = sx + lbW*0.5
                local bkgSp = G_addScale9Sp(cell, ccp(sx, sy), bkgStr, CCRect(50, 20, 1, 1), CCSizeMake(lbW, lbH), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local arrowPic = "ac_hhzf_arrow_blue.png"
                if bkgStr == "ac_hhzf_sate_3.png" then
                    arrowPic = "ac_hhzf_arrow_gray.png"
                end
                if i~=5 then
                    sx = sx + lbW*0.5
                    local arrowSp = G_addSp(cell, ccp(sx, sy), arrowPic, {anchorCcp=ccp(0,0.5), childNum=1})
                    sx = sx + G_getW(arrowSp)
                end
                local lb = G_addWrapLb(bkgSp, ccp(0, G_getH(bkgSp)*0.5), getlocal("ac_hhzf_main_ui_fight_lb"..i), G_getLS(20,18), G_getW(bkgSp), {anchorCcp=ccp(0, 0.5),lbType="center", childNum=3, fColor=lbColor})
            end
        end

        local function gotoFightFun()
            acHhzfVoApi:joinFight(self.layerNum, function()
                self.parent:close()
            end)
        end

        -- 底部按钮状态
        local sy = 50
        if fightState==7 then
            G_addWrapLb(cell, ccp(20, sy), getlocal("ac_hhzf_main_ui_fight_state3"), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
        elseif fightState==0 then --未报名
            if vo.fr>cfg.joinLimit then
                G_addWrapLb(cell, ccp(20, sy), getlocal("ac_hhzf_main_ui_fight_state2", {cfg.joinLimit}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
            else
                G_addBtn(cell, self.layerNum, ccp(G_SW*0.5, sy), getlocal("ac_hhzf_main_ui_fight_btn1"), "ac_hhzf_btn_yellow.png", "ac_hhzf_btn_yellow.png", baoMingFun, {anchorCcp=ccp(0.5,0.5), touchNum=4, tag=1, fColor=ccc3(44,44,44)})
            end
        elseif fightState==1 then --匹配
            G_addWrapLb(cell, ccp(20, sy), getlocal("ac_hhzf_main_ui_fight_state1"), G_getLS(22,20), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(227,139,105)})
        elseif fightState==2 or fightState==3 then --准备or战斗
            if vo.rid==-1 then
                G_addWrapLb(cell, ccp(20, sy+20), getlocal("ac_hhzf_main_ui_fight_state8"), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
            else
                G_addBtn(cell, self.layerNum, ccp(G_SW*0.5,sy), getlocal("ac_hhzf_main_ui_fight_btn2"), "ac_hhzf_btn_blue.png", "ac_hhzf_btn_blue.png", gotoFightFun, {anchorCcp=ccp(0.5,0.5), touchNum=4, fColor=ccc3(44,44,44)})
            end
        elseif fightState==4 then --未开始
            G_addBtn(cell, self.layerNum, ccp(G_SW*0.5,sy), getlocal("ac_hhzf_main_ui_fight_btn3"), "ac_hhzf_btn_green.png", "ac_hhzf_btn_green.png", baoMingFun, {anchorCcp=ccp(0.5,0.5), touchNum=4, tag=2, fColor=ccc3(44,44,44)})
        elseif fightState==5 or fightState==6 then --已打过  --已错过
            G_addWrapLb(cell, ccp(20, sy+20), getlocal("ac_hhzf_main_ui_fight_state"..fightState), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
            local todayTimeZero = G_getWeeTs(base.serverTime)
            local endTimeZero = vo.et - 3600*24*2
            if todayTimeZero<endTimeZero then
                local startTime = todayTimeZero+3600*24 --开始时间
                G_addWrapLb(cell, ccp(20, sy-20), getlocal("ac_hhzf_main_ui_fight_state4", {G_getDateStr(startTime)}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=ccc3(227,139,105)})
            end
        end

        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


