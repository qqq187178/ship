acLoggingDialog=commonDialog:new()

function acLoggingDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self

    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingPlayerVo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingMapVo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingTreeVo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild1Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild2Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild3Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild4Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild5Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuild6Vo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingBuildInfoPanel"
    G_ap("public/acLogging/people")
    G_ap("public/acLogging/peopleTree")
    G_ap("public/acLogging/loggingMap")
    G_ap("public/acLogging/loggingBuild")
    G_ap("public/acLogging/loggingMapTree")
    G_ap("public/acLogging/loggingMapCell")

    self.UI_MAIN = 1
    self.UI_TREE = 2
    self.UI_UNLOCK = 3
    self.UI_BUILD = 4
    self.curUidx = self.UI_MAIN
	return nc
end	

function acLoggingDialog:dispose()
    self.mapVo:dispose()
    eventDispatcher:removeEventListener("acLoggingRefreshRes",self.listener)
    G_rp("public/acLogging/people")
    G_rp("public/acLogging/peopleTree")
    G_rp("public/acLogging/loggingMap")
    G_rp("public/acLogging/loggingBuild")
    G_rp("public/acLogging/loggingMapTree")
    G_rp("public/acLogging/loggingMapCell")

    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID)
    self.fastTickID = nil
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickID)
    self.tickID = nil

    if self.fightScene and tolua.cast(self.fightScene, "CCLayer") then
        self.fightScene:stopAllActions()
        self.fightScene:removeFromParentAndCleanup(true)
        self.fightScene = nil
    end
end

function acLoggingDialog:initTableView()
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fmhd then
            acLoggingVoApi:updateData(sData.data.fmhd)
            self:initView()
        end
    end
    socketHelper:fmhd_get(requestCallBack)
end

function acLoggingDialog:initView()
    local vo = acLoggingVoApi:getAcVo()
    self.refreshCount = 0
    local function listener(event,data)
      self:refresh_ui_res()
    end
    self.listener = listener
    eventDispatcher:addEventListener("acLoggingRefreshRes",listener)
    self.panelLineBg:setVisible(false)
    G_addSp(self.bgLayer, ccp(G_SW-10, G_SH-10), "acLogging_mainClose.png", {anchorCcp=ccp(1,1), childNum=10, layerNum=self.layerNum, touchNum=6, callFun=function()
        self:close()
    end})

    self.oldJoystickCp=ccp(G_SW*0.5,150)
    self.joystickCp=self.oldJoystickCp--摇杆位置
    self.joystickDis=100 --摇杆内球移动半径
    self.ftCount=1 --用来fastTick记次数
    self.checkNum=1 --跳帧检测，跳几次 2性价比最高

    StopBackGroundMusic()

    self.chapterId=chapterId
    self.playerId=playerId

    self.fightScene = CCLayer:create()
    self.fightScene:setAnchorPoint(ccp(0, 0))
    self.fightScene:setPosition(0, 0)
    self.bgLayer:addChild(self.fightScene)

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)

        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 4, false)
    self.scrollLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.scrollLayer:setPosition(0, 0)
    self.fightScene:addChild(self.scrollLayer)

    -- 移动层
    self.moveLayer=CCNode:create()
    self.fightScene:addChild(self.moveLayer, 1)

    -- 解锁层
    self.unlockLayer=CCNode:create()
    self.fightScene:addChild(self.unlockLayer, 2)

    -- ui层
    self.uiLayer=CCNode:create()
    self.fightScene:addChild(self.uiLayer, 5)

    self.ui_resLayer=CCNode:create()
    self.fightScene:addChild(self.ui_resLayer, 6)

    -- 移动层中的地图层
    self.mapLayer=CCNode:create()--CCSpriteBatchNode:create("public/sio/sioFight.pvr.ccz")
    self.moveLayer:addChild(self.mapLayer, 1)

    self.mapVo=acLoggingMapVo:new()
    self.mapVo:initMap(self)

    local function tmpFastTick(dt)
        return self:fastTick(dt)
    end
    self.fastTickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpFastTick, 0, false)

    local function tmpTick(dt)
        return self:tick(dt)
    end
    self.tickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpTick, 1, false)

    self:refresh_ui_main()
    self:refresh_ui_res()

    self.touchMask=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum, callFun=function() print("wait") end, touchNum=10, opacity=0} )
    self:hideWait()
end

function acLoggingDialog:showWait()
    self.touchMask:setPositionX(0)
    if self.isTouchJoySp then
        self:setJoyStickPos(self.oldJoystickCp.x, self.oldJoystickCp.y)
        self.isTouchJoySp=nil
        self.mapVo:stopRun()
    end
end

function acLoggingDialog:hideWait()
    self.touchMask:setPositionX(9999)
end

-- 切换UI 1是主UI 2是砍树 3是解锁格子 4是建筑详情
function acLoggingDialog:changeUi(uIdx)
    local oldUIdx = self.curUidx
    self.curUidx = uIdx
    if self.uiLayer then
        self.uiLayer:removeFromParentAndCleanup(true)
        self.uiLayer = nil
    end
    self.uiLayer=CCNode:create()
    self.fightScene:addChild(self.uiLayer, 2)

    if self.cutSp then
        self.cutSp:removeFromParentAndCleanup(true)
        self.cutSp = nil
    end

    -- if self.unlockLayer then
    --     self.unlockLayer:setVisible(false)
    --     self.unlockLayer:setPositionX(9999)
    -- end

    if uIdx==self.UI_MAIN then
        self:refresh_ui_main()
        if self.curUidx~=oldUIdx then
            self.uiLayer:setPositionX(9999)
            local px,py=self.mapVo:getPlayerPos()
            local mx, my = self.mapVo:checkMoveMap(G_SW*0.5-px, G_SH*0.5-py)
            self:focusScene(mx, my, function()
                self.uiLayer:setPositionX(0)
            end)
        end
    elseif uIdx==self.UI_TREE then
        self:refresh_ui_tree()
    elseif uIdx==self.UI_UNLOCK then
        -- self.unlockLayer:setVisible(true)
        -- self.unlockLayer:setPosition(G_getPx(self.moveLayer), G_getPy(self.moveLayer))
        self:refresh_ui_unlock()
    elseif uIdx==self.UI_BUILD then
        self.ui_build_layer:setVisible(true)
        self.ui_build_layer:setPositionX(0)
    end
end

function acLoggingDialog:cutTree(x, y)
    local scale = G_SH/acLoggingVoApi:getCfg2().mapH
    local cx = (x - G_getPx(self.moveLayer))/scale
    local cy = (y - G_getPy(self.moveLayer))/scale
    local mx = cx - G_getPx(self.cutSp)
    local my = cy - G_getPy(self.cutSp)
    self.cutSp:setPosition(cx, cy)
    local rect = acLoggingVoApi:getCfg2().cutRect
    local newRect = CCRect(cx+rect.x, cy+rect.y, rect.width, rect.height)
    local cutTb = self.mapVo:checkCutTree(self.isLeftTree, newRect)
    for k,v in pairs(cutTb) do
        table.insert(self.cutTb, v)
    end

    -- if x>500 or x<150 or y>G_SH-150 or y<150 then
    --     local gx,gy=0,0
    --     if my>0 and y>G_SH*0.5 or my<0 and y<G_SH*0.5 then
    --         gy = my
    --     end
    --     if mx>0 and x>G_SW*0.5 or mx<0 and x<G_SW*0.5 then
    --         gx = mx
    --     end
    --     -- 左右需要手动切换，不然没法告诉后端参数
    --     if self.isLeftTree==true and G_getPx(self.moveLayer)<-800 then
    --         gx = 0
    --     end
    --     if self.isLeftTree==false and G_getPx(self.moveLayer)>-800 then
    --         gx = 0
    --     end

    --     mx,my = self.mapVo:checkMoveMap(G_getPx(self.moveLayer)-gx, G_getPy(self.moveLayer)-gy)
    --     self.moveLayer:setPosition(mx,my)
    --     self.unlockLayer:setPosition(mx,my)
    -- end

    -- test
    -- if self.testCutSp==nil then
    --     self.testCutSp = G_addSp(self.cutSp, ccp(rect.x+G_getW(self.cutSp)*0.5, rect.y+G_getH(self.cutSp)*0.5), "acLogging_proRed.png", {anchorCcp=ccp(0,0)})
    --     self.testCutSp:setScaleX(rect.width/G_getW(self.testCutSp))
    --     self.testCutSp:setScaleY(rect.height/G_getH(self.testCutSp))
    -- end
end

function acLoggingDialog:refresh_ui_res()
    self.ui_resLayer:removeAllChildrenWithCleanup(true)
    local vo = acLoggingVoApi:getAcVo()
    local topBkgSp = G_addSp(self.ui_resLayer, ccp(0,G_SH), "acLogging_topResBkg.png", {noTouch=true, anchorCcp = ccp(0, 1), childNum = 1})
    local sx = 20
    local sy = G_getH(topBkgSp)*0.5
    local p3Icon = G_addSp(topBkgSp, ccp(sx, sy), "acLogging_p3.png", {anchorCcp = ccp(0, 0.5), scale=0.4})
    sx = sx + 40
    local p3Lb = G_addLb(topBkgSp, ccp(sx, sy), vo.p3, 20, {anchorCcp=ccp(0,0.5)})
    sx = sx + G_getW(p3Lb)+60
    local p1Icon = G_addSp(topBkgSp, ccp(sx, sy), "acLogging_p1.png", {anchorCcp = ccp(0, 0.5), scale=0.4})
    sx = sx + 40
    local p1Lb = G_addLb(topBkgSp, ccp(sx, sy), vo.p1, 20, {anchorCcp=ccp(0,0.5)})
    sx = sx + G_getW(p1Lb)+60
    local goldIcon = G_addSp(topBkgSp, ccp(sx, sy), "IconGold.png", {anchorCcp = ccp(0, 0.5)})
    sx = sx + 35
    G_addLb(topBkgSp, ccp(sx, sy), FormatNumber(playerVoApi:getGems()), 20, {anchorCcp=ccp(0,0.5)})
    G_addInfoBtn(topBkgSp, self.layerNum, ccp(500, sy), 9, "ac_logging_info", {paramTb={anchorCcp=ccp(0,0.5)}})

    self.mapVo:refreshUnlockSp() --刷新解锁地块的消耗

    local timeBkgSp = G_addSp(topBkgSp, ccp(0,G_getH(topBkgSp)), "acLogging_topTimeBkg.png", {noTouch=true, anchorCcp = ccp(0, 1), childNum = 0})

    local st1, et1 = acLoggingVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(timeBkgSp, ccp(G_getW(topBkgSp)/2-100,70), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0.5), childNum=5, lbType="right", lbTypeV="center", isBold=true})
    G_addWrapLb(timeBkgSp, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="center", isBold=true})
end

function acLoggingDialog:refresh_ui_tree()
    G_addSp(self.uiLayer, ccp(0,0), "acLogging_cutTree_bottomMask.png", {anchorCcp = ccp(0, 0), childNum = 1})
    self.isLeftTree = true
    -- 退出
    G_addSp(self.uiLayer, ccp(60,60), "acLogging_btnExit.png", {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=function()
        self:changeUi(self.UI_MAIN)
    end})

    -- 切换
    G_addSp(self.uiLayer, ccp(150,60), "acLogging_btnRefresh.png", {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=function()
        self.isLeftTree = not self.isLeftTree
        local cfg2 = acLoggingVoApi:getCfg2()
        local tPosTb = self.isLeftTree==true and cfg2.leftTreeFocus or cfg2.rightTreeFocus
        local mx, my = self.mapVo:checkMoveMap(G_SW*0.5-tPosTb[1], G_SH*0.5-tPosTb[2])
        self.uiLayer:setPositionX(9999)
        self.cutSp:setVisible(false)
        self:focusScene(mx, my, function()
            local cfg2 = acLoggingVoApi:getCfg2()
            local scale = G_SH/cfg2.mapH
            local localPoint = self.moveLayer:convertToWorldSpace(ccp(mx, 100))
            local cx = -1*mx/scale+G_SW*0.5/scale
            local cy = -1*my/scale+100/scale
            self.cutSp:setPosition(cx, cy)
            self.cutSp:setVisible(true)
            self.uiLayer:setPositionX(0)
        end)
    end})

    -- 生长
    G_addSp(self.uiLayer, ccp(G_SW-60,60), "acLogging_btnGrow.png", {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=6, callFun=function()
        print("grow")
        local vo = acLoggingVoApi:getAcVo()
        local cfg = acLoggingVoApi:getCfg2()
        local resetNum = vo.c and vo.c+1 or 1
        local costNum = cfg.resetCost[resetNum] or cfg.resetCost[#cfg.resetCost]
        local function goGrowFun()
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fmhd then
                    acLoggingVoApi:updateData(sData.data.fmhd)
                    self.mapVo:huiFu(self.isLeftTree)
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                end
            end
            socketHelper:fmhd_retrees(self.isLeftTree and 1 or 2, requestCallBack)
        end
        local hasNoCut,isAllNoCut = self.mapVo:getCutTreeDesc(self.isLeftTree)
        
        if isAllNoCut==true then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("acLogging_reset_tree_tips3"), nil,self.layerNum+1)
        elseif hasNoCut==true then
            smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goGrowFun,getlocal("dialog_title_prompt"),getlocal("acLogging_reset_tree_tips", {costNum}), getlocal("acLogging_reset_tree_tips2"),nil,self.layerNum+1,nil,nil,nil,nil,nil,nil,G_ColorRed)
        else
            smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goGrowFun,getlocal("dialog_title_prompt"),getlocal("acLogging_reset_tree_tips", {costNum}), nil,nil,self.layerNum+1)
        end
    end})
end

function acLoggingDialog:focusScene(mx, my, callback)
    E_moveTo(self.moveLayer, ccp(mx, my), 0.5, callback)
    E_moveTo(self.unlockLayer, ccp(mx, my), 0.5)
end

function acLoggingDialog:gotoUnlock()
    local cfg2 = acLoggingVoApi:getCfg2()
    local cellSp = self.mapVo:getCellSpById()
    local tx,ty = G_getPx(cellSp), G_getPy(cellSp)
    local mx, my = self.mapVo:checkMoveMap(G_SW*0.5-tx, G_SH*0.5-ty)
    self:focusScene(mx, my)
    self:changeUi(self.UI_UNLOCK)
end

function acLoggingDialog:refresh_ui_main()
    local cfg = acLoggingVoApi:getCfg2()
    self.moveLayer:setScale(1)
    self.unlockLayer:setScale(1)

    G_addSp(self.uiLayer, ccp(0,0), "acLogging_mainuiBottomMask.png", {anchorCcp = ccp(0, 0), childNum = 1})
    -- 摇杆
    self.joystickBkgSp=G_addSp(self.uiLayer, self.joystickCp, "acLogging_handler2.png", {anchorCcp = ccp(0.5, 0.5), childNum = 101})
    self.joystickSp = G_addSp(self.uiLayer, self.joystickCp, "acLogging_handler1.png", {anchorCcp = ccp(0.5, 0.5), childNum = 102})
    
    -- 砍树
    G_addSp(self.uiLayer, ccp(560,100), "acLogging_btnCut.png", {anchorCcp=ccp(0.5,0.5), childNum=10, scale=1, layerNum=self.layerNum, touchNum=5, callFun=function()
        local cfg2 = acLoggingVoApi:getCfg2()
        local scale = G_SH/cfg2.mapH
        self.moveLayer:setScale(scale)
        self.unlockLayer:setScale(scale)
        local mx, my = self.mapVo:checkMoveMap(G_getPx(self.moveLayer), G_getPy(self.moveLayer))
        self.moveLayer:setPosition(mx,my)
        self.unlockLayer:setPosition(mx,my)
        local tPosTb = cfg2.leftTreeFocus
        local mx, my = self.mapVo:checkMoveMap(G_SW*0.5-tPosTb[1], G_SH*0.5-tPosTb[2])
        self:focusScene(mx, my, function()
            local localPoint = self.moveLayer:convertToWorldSpace(ccp(mx, 100))
            local cx = -1*mx/scale+G_SW*0.5/scale
            local cy = -1*my/scale+100/scale
            self.cutSp = G_addSp(self.moveLayer, ccp(cx,cy), "acLogging_dj.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
        end)
        self:changeUi(self.UI_TREE)
    end})

    if self.mapVo:getCellSpById() then
        --  解锁
        G_addSp(self.uiLayer, ccp(560,220), "acLogging_btn_unlock.png", {anchorCcp=ccp(0.5,0.5), childNum=10, scale=1, layerNum=self.layerNum, touchNum=5, callFun=function()
            self:gotoUnlock()
        end})
    end

    -- 领奖记录
    G_addSp(self.uiLayer, ccp(80,100), "ac_common_img2.png", {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=function()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local function showNoRecord()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acLogging_log_draw_tips"),30)
                end
                local log = sData.data.log
                if log==nil or log[1]==nil then
                    showNoRecord()
                    do return end
                end

                local record={}
                for k,v in pairs(log) do
                    local reward=FormatItem(v[2][1], true, true)
                    local reward2=FormatItem(v[2][2], true, true)
                    for k,v in pairs(reward2) do
                        table.insert(reward, v)
                    end
                    local color = {G_ColorWhite}
                    local titleS = getlocal("acLogging_log_title",{})
                    table.insert(record,{award=reward,desc=titleS,time=v[3],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,false,20)
            end
        end
        socketHelper:fmhd_getlog(requestCallBack)
    end})

    -- 奖励展示
    G_addSp(self.uiLayer, ccp(80,180), "common_btn_reward.png", {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=5, callFun=function()
        -- G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "",cfg.pool,getlocal("acLogging_unlock_reward_title"), 4, {okBtnStr=getlocal("confirm"), showProNum=true, okFunc=function()end, btnPicTb = {"newGreenBtn.png","newGreenBtn.png"}})

        -- local award=cfg.pool
        -- local award2=cfg.pool
        -- local titleStr=getlocal("acLogging_unlock_reward_title")
        -- local titleStr2=getlocal("acLogging_unlock_reward_title")
        -- G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2)


        self:showRewardDialog()
    end})
end

-- 奖励预览弹板
function acLoggingDialog:showRewardDialog()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjRewardSD"
    local cfg = acLoggingVoApi:getCfg2()
    local td = acDxwjRewardSD:new()
    local rewardList = {
        FormatItem(cfg.pool, nil, true),
        self:getPoolCfg(),
    }
    local titleTb = {
        getlocal("acLogging_unlock_reward_title"),
        getlocal("ac_logging_rd_desc2"),
    }
    local addDescTb = {
        getlocal("ac_yxzhq_rDesc1"),
        getlocal("ac_logging_rd_desc22")
    }
    local initData = {
        type="fmgc",
        layerNum = self.layerNum+1,
        width = 540,
        height = 500,
        titleStr = getlocal("super_weapon_challenge_reward_preview"),
        noTouch = true,
        rankList = rewardList,
        titleTb = titleTb,
        noFormatR = true,
        addDescTb = addDescTb
    }
    td:init(initData)
end

function acLoggingDialog:getPoolCfg()
    local cfg = acLoggingVoApi:getCfg2()
    local rdTb = {}
    for k,v in pairs(cfg.mapList) do
        if v.s then
            local rd = FormatItem(v.r)
            for k2,v2 in pairs(rd) do
                v2.index = v.i
                table.insert(rdTb, v2)
            end
        end
    end
    table.sort( rdTb, function(a,b)
        return a.index<b.index
    end )
    return rdTb
end

function acLoggingDialog:refresh_ui_unlock()
    --  解锁
    local unlockBtn = G_addSp(self.uiLayer, ccp(560,220), "acLogging_btn_unlock.png", {anchorCcp=ccp(0.5,0.5), childNum=10, scale=1, layerNum=self.layerNum, touchNum=5, callFun=function()
        self:changeUi(self.UI_MAIN)
    end})
end

function acLoggingDialog:changeJoyStickPos(mx, my)
    local jx=self.joystickCp.x
    local jy=self.joystickCp.y
    local rotationNum=getR2(ccp(jx,jy), ccp(mx,my))
    local dis=G_getDistance(jx, jy, mx, my)
    if dis<=self.joystickDis then
        self.joystickSp:setPosition(mx, my)
    else
        local sx,sy = G_getRoyjockPos(mx, my, jx, jy, self.joystickDis, dis)
        self.joystickSp:setPosition(sx, sy)
    end
    return rotationNum
end

function acLoggingDialog:setJoyStickPos(x,y)
    self.joystickBkgSp:setPosition(x,y)
    self.joystickSp:setPosition(x,y)
    self.joystickCp=ccp(x,y)
    self.isTouchJoySp=self.joystickSp
    self.isTouchJoySp.rotationNum=0
end

function acLoggingDialog:playerMove(dt)
    local px,py=self.mapVo:getPlayerPos()
    local sx,sy,ax,ay=G_moveXY2(px, py, self.isTouchJoySp.rotationNum, self.mapVo:getMoveSpeed()*dt)
    self.mapVo:move(sx, sy, ax, ay, self.isTouchJoySp.rotationNum)
end

function acLoggingDialog:touchEvent(fn, x, y, touch)
    if fn == "began" then
        if self.curUidx==self.UI_MAIN and G_getDistance(self.oldJoystickCp.x, self.oldJoystickCp.y, x, y)<self.joystickDis then
            self:setJoyStickPos(x,y)
            self.mapVo:startRun()
        end
        self.cutTb = {}
        return true
    elseif fn == "moved" then
        if self.curUidx==self.UI_TREE and self.cutSp then
            self:cutTree(x, y)
        end
        if self.isTouchJoySp==nil then
            return
        end
        self.isTouchJoySp.rotationNum=math.ceil(self:changeJoyStickPos(x, y))
    elseif fn == "ended" then
        if self.curUidx==self.UI_TREE and self.cutSp then
            local scale = G_SH/acLoggingVoApi:getCfg2().mapH
            local mx = G_getPx(self.moveLayer)
            local my = G_getPy(self.moveLayer)
            local localPoint = self.moveLayer:convertToWorldSpace(ccp(mx, 100))
            local cx = -1*mx/scale+G_SW*0.5/scale
            local cy = -1*my/scale+100/scale
            self.cutSp:setPosition(cx, cy)

            if #self.cutTb>0 then
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.fmhd then
                        acLoggingVoApi:updateData(sData.data.fmhd)
                        self.cutTb = {}
                        eventDispatcher:dispatchEvent("acLoggingRefreshRes")
                    end
                end
                socketHelper:fmhd_cuttree(self.cutTb, self.isLeftTree and 1 or 2, requestCallBack)
            end
        end
        if self.isTouchJoySp==nil then
            return
        end
        self:setJoyStickPos(self.oldJoystickCp.x, self.oldJoystickCp.y)
        self.isTouchJoySp=nil
        self.mapVo:stopRun()
    end
end

function acLoggingDialog:tick()
    if acLoggingVoApi:isOver()==true then
        self:hideWait()
        self:close()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        return
    end
    if self.mapVo==nil then
        return
    end
    self.mapVo:tick()
    local vo = acLoggingVoApi:getAcVo()
    -- 检测每日树林恢复
    if vo.rt1 and self.refreshCount and base.serverTime>=acLoggingVoApi:getNextRefreshTreeTime() and self.refreshCount==0 then
        
        self.refreshCount = self.refreshCount + 1
        print("树林进行恢复啦")
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fmhd then
                self.refreshCount = 0
                acLoggingVoApi:updateData(sData.data.fmhd)
                local vo = acLoggingVoApi:getAcVo()
                -- self.refreshTime = acLoggingVoApi:getNextRefreshTreeTime()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acLogging_tree_full"),30)
                self.mapVo:huiFu(true)
                self.mapVo:huiFu(false)
                self.refreshCount = 0
            end
        end
        socketHelper:fmhd_get(requestCallBack)
    end
end

function acLoggingDialog:fastTick(dt)
    if self.ftCount then
        if(dt <= 0 or dt >= 1)then
            do return end
        end
        self.ftCount=self.ftCount+1
        if self.ftCount>self.checkNum then
            self.ftCount=1
        else
            return
        end
        self.mapVo:fastTick(dt)

        if self.isTouchJoySp then
            self:playerMove(dt)
        end
    end
end
