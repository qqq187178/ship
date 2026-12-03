-- 幻海争锋地图，UI层
acHhzfMapUIVo={}
function acHhzfMapUIVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.mapDataLastTime = nil --上一次请求地图或建筑数据的时间戳
    self.socketFlag = nil --socket2连接标识
    self.socketInfo = nil -- socket2的ip和端口
    self.buildingTb={}
    self.findCd = 0
    self.isFighting = false --是否战斗中
    self.STATE_going = 1
    self.STATE_back = 2
    self.STATE_wangCheng = 3
    self.STATE_caiji = 4
    self.STATE_error = 5
    self.reqCd = 0
    self.findMonsterIdx = 1
    -- self.reqList1 = {}
    self.reqList2 = {}
    return nc
end

function acHhzfMapUIVo:dispose()
    eventDispatcher:removeEventListener("socket2.hhzf.fight.slotList",self.backFun)
    if self.hitSp then
        self.hitSp:stopAllActions()
        self.hitSp:removeFromParentAndCleanup(true)
        self.hitSp = nil
    end
    self.mapDataLastTime = nil
    self.socketFlag = nil
    self.socketInfo = nil
    self.buildingTb = nil
    self.reqCd = 0
    -- self.reqList1 = {}
    self.reqList2 = {}
end

function acHhzfMapUIVo:beHitEff()
    if self.hitSp==nil then
        self.hitSp = G_addSp(self.uiLayer, ccp(0,0), "zjdmx_fight_hit_eff.png", {anchorCcp = ccp(0, 0), childNum=20})
        self.hitSp:setScaleX(G_SW/G_getW(self.hitSp))
        self.hitSp:setScaleY(G_SH/G_getH(self.hitSp))
        self.hitSp:setOpacity(0)

        E_fade(self.hitSp, 1, 180)
        E_fade(self.hitSp, 1, 0, nil, 1)
        E_fade(self.hitSp, 1, 180, nil, 2)
        E_fade(self.hitSp, 1, 0, nil, 3)
        E_fade(self.hitSp, 1, 180, nil, 4)
        E_fade(self.hitSp, 1, 0, nil, 5)
        E_fade(self.hitSp, 1, 180, nil, 6)
        E_fade(self.hitSp, 1, 0, nil, 7)
        E_fade(self.hitSp, 1, 180, nil, 8)
        E_fade(self.hitSp, 1, 0, nil, 9) 
    end
end

function acHhzfMapUIVo:tick()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local fightState = acHhzfVoApi:curFightState()
    local todayTimeZero = G_getWeeTs(base.serverTime)

    if self.p4Lb then
        self.p4Lb:setString(vo.point or "") --采集数量
    end
    if fightState==2 then --距离战斗开始
        self.isFighting = false
        self.timeLb1:setString(getlocal("ac_hhzf_fight_tip2"))
        self.timeLb2:setString(G_formatActiveDate(vo.ast+cfg.prepTime - base.serverTime))
    elseif fightState==3 then --距离战斗结束
        self.isFighting = true
        local lastTime = vo.ast + cfg.duration - base.serverTime
        self.timeLb1:setString(getlocal("ac_hhzf_fight_tip3"))
        self.timeLb2:setString(G_formatActiveDate(vo.ast + cfg.duration - base.serverTime))
        if lastTime<=10 then
            local fColor = lastTime%2==0 and G_ColorRed or G_ColorWhite
            self.timeLb2:setColor(fColor)
            self:beHitEff()
        end
    end

    if vo.ast+cfg.duration-base.serverTime<=0 then
        G_closeAllCommonDialog()
        acHhzfVoApi:showMainDialog(self.layerNum, nil, true)
        return
    end

    -- 迁城
    local moveCd = vo.ast + cfg.useMoveLimit - base.serverTime
    if self.moveTimeLb and moveCd>0 then
        self.moveTimeLb:setString(G_formatActiveDate(moveCd))
    elseif self.moveTimeBkg then
        self.moveTimeLb:removeFromParentAndCleanup(true)
        self.moveTimeLb = nil
        self.moveTimeBkg:removeFromParentAndCleanup(true)
        self.moveTimeBkg = nil
    end

    -- 技能
    local cfgInfo = acHhzfVoApi:getSelectInfo()
    local skillCd = cfgInfo.timeType>0 and cfgInfo.time or 0
    if skillCd>0 and self.skillTimeLb then
        self.skillTimeLb:setVisible(true)
        self.skillTimeBkg:setVisible(true)
        self.skillTimeLb:setString(G_formatActiveDate(skillCd))
        local fColor = cfgInfo.timeType==1 and G_ColorEquipGreen or G_ColorRed
        self.skillTimeLb:setColor(fColor)
    elseif self.skillTimeLb then
        self.skillTimeLb:setVisible(false)
        self.skillTimeBkg:setVisible(false)
    end

    if self.findCd > 0 then
        self.findCd = self.findCd - 1
    end

    if self.isFighting == true then
        self:checkSkill1()
    end
    
    -- 每秒检查行军队列缩略面板
    self:checkFleetSlotChange()

    -- 战斗记录红点
    local tipT = G_getCache("ac_hhzf_fight_log_redTip")
    if tipT and tipT=="1" then
        self.redSp_log:setVisible(true)
    else
        self.redSp_log:setVisible(false)
    end
    
end

function acHhzfMapUIVo:checkSkill1()
    local vo = acHhzfVoApi:getAcVo()
    -- 如果带了技能s1
    if vo.skills["s1"] then
        local reqCd = acHhzfVoApi:getCfg().skillList.s1.vt[1]*60
        if self.reqCd > reqCd then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData2(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                end
            end
            print("带了技能s1，按时同步数据")
            socketHelper2:seawarserver_resource(realSwitchSubTab)
            self.reqCd = 0
        else
            self.reqCd = self.reqCd + 1
        end
    end
end

function acHhzfMapUIVo:initUI(uiLayer, layerNum)
    self.uiLayer = uiLayer
    self.layerNum = layerNum

    self.showMiniFleetSlotFlag = false -- 是否显示行军队列小面板
    self.miniFleetSlotLayer = nil -- 行军队列缩略小面板
    self.miniFleetSlotTv = nil -- 行军队列缩略的tableview
    self.fleetSlotTab = nil -- 行军队列数据
    self.tickFleetIcon = {} -- 用于刷新行军队列的icon
    self.tickFleetTimer = {} -- 用于刷新行军队列的进度条

    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local pNum = acHhzfVoApi:getCurFightPeopleNum() -- 战斗人数

    self.topBgSp = G_addSp(self.uiLayer, ccp(0, G_SH), "ac_hhzf_fight_panel_bkg2.png", {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=function()end})
    local tw = G_getW(self.topBgSp)
    local th = G_getH(self.topBgSp)

    --头像
    self.pic = playerVoApi:getPic()
    local photoBoxTb = playerVoApi:getPicOther()
    if photoBoxTb then 
        local picBox = photoBoxTb[1]
        local picAdd = photoBoxTb[2]
    end
    local sy = 25
    G_addSp(self.topBgSp, ccp(0, sy), "ui22_headBg.png", {anchorCcp=ccp(0,1), childNum=1})
    local photoSp = playerVoApi:getPhotoContainer(playerVoApi:getPic(),picBox,picAdd,playerVoApi:getUid(),"ui22_headBorder.png")
    photoSp:setAnchorPoint(ccp(0,1))
    photoSp:setScale(80/photoSp:getContentSize().height)
    photoSp:setPosition(3,sy-5)
    self.topBgSp:addChild(photoSp,4)

    -- 采集数量
    local iconSp = G_addSp(self.topBgSp, ccp(tw*0.5-55, th - 25), "ac_hhzf_item_p4.png", {anchorCcp=ccp(1,0.5), scale=0.4})
    self.p4Lb = G_addLb(self.topBgSp, ccp(tw*0.5+2, th - 25), "0", 20, {anchorCcp=ccp(0.5, 0.5)})
    local arrowBtn = G_addSp(self.topBgSp, ccp(tw*0.5+60, th - 25), "ac_hhzf_fight_arrow.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum, touchNum=4, callFun=function()
            if self:checkFightNoStart() then
                return
            end
            acHhzfVoApi:showFightRankSD(self.layerNum+1)
        end})

    -- 战斗人数
    local pIcon=G_addSp(self.topBgSp, ccp(450, th - 20), "ac_hhzf_icon_people.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(self.topBgSp, ccp(G_getPx(pIcon)+G_getW(pIcon)+10, th - 20), pNum, 20, {anchorCcp=ccp(0, 0.5)})

    -- 战场时间
    local iconSp = G_addSp(self.topBgSp, ccp(tw*0.5, 0), "ac_hhzf_fight_time_bkg.png", {anchorCcp=ccp(0.5,1), childNum=-2})
    self.timeLb1 = G_addWrapLb(iconSp, ccp(0, G_getH(iconSp)-15), "", G_getLS(20,18), G_getW(iconSp), {anchorCcp=ccp(0, 0.5),lbType="center"})
    self.timeLb2 = G_addLb(iconSp, ccp(G_getW(iconSp)*0.5, 15), "00:00:00", 20, {anchorCcp=ccp(0.5, 0.5)})

    -- 本轮禁用
    local noBkg = G_addSp(self.topBgSp, ccp(tw, sy), "ac_hhzf_fight_no_bkg.png", {anchorCcp=ccp(1,1), childNum=-1, layerNum=self.layerNum, touchNum=3, callFun=function()end})
    local arrowSp = nil
    local cacheKey = "ac_hhz_arrow_isShow"..vo.ast
    arrowSp = G_addSp(noBkg, ccp(G_getW(noBkg)*0.5, -23), "ac_hhzf_fight_arrow2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=4, callFun=function()
        local curR = arrowSp:getRotation()
        if curR==0 then
            G_setCache(cacheKey,"1")
            noBkg:setPositionY(sy+G_getH(noBkg))
            arrowSp:setRotation(180)
            self.smallMapBtn:setPositionY(G_getH(self.topBgSp)-60)
        else
            G_setCache(cacheKey,"0")
            noBkg:setPositionY(sy)
            arrowSp:setRotation(0)
            self.smallMapBtn:setPositionY(G_getH(self.topBgSp)-160)
        end        
    end})

    local nw = G_getW(noBkg)
    local nh = G_getH(noBkg)
    G_addWrapLb(noBkg, ccp(0, nh-20), getlocal("ac_hhzf_fight_tip4"), G_getLS(20,18), nw, {anchorCcp=ccp(0, 0.5),lbType="center"})
    local sy = 30

    local lbW = nw*0.3
    local noSysStr1 = "ac_hhzf_fight_no_"..cfg.disableSystem[vo.sys[1]]
    G_addSp(noBkg, ccp(nw*0.2, sy), noSysStr1..".png", {anchorCcp=ccp(0.5,0)})
    G_addWrapLb(noBkg, ccp(nw*0.2, sy-8), getlocal(noSysStr1), G_getLS(18,16), lbW, {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    if vo.sys[3] then
        local noSysStr2 = "ac_hhzf_fight_no_"..cfg.disableSystem[vo.sys[3]]
        G_addSp(noBkg, ccp(nw*0.5, sy), noSysStr2..".png", {anchorCcp=ccp(0.5,0)})
        G_addWrapLb(noBkg, ccp(nw*0.5, sy-8), getlocal(noSysStr2), G_getLS(18,16), lbW, {anchorCcp=ccp(0.5, 0.5),lbType="center"})
    end

    if vo.sys[2] then
        local noSysStr2 = "ac_hhzf_fight_no_"..cfg.disableSystem[vo.sys[2]]
        G_addSp(noBkg, ccp(nw*0.8, sy), noSysStr2..".png", {anchorCcp=ccp(0.5,0)})
        G_addWrapLb(noBkg, ccp(nw*0.8, sy-8), getlocal(noSysStr2), G_getLS(18,16), lbW, {anchorCcp=ccp(0.5, 0.5),lbType="center"})
    end
    
    -- 小地图
    self.smallMapBtn = G_addSp(self.topBgSp, ccp(G_SW-5, G_getH(self.topBgSp)-160), "ac_hhzf_fight_btn_map.png", {anchorCcp=ccp(1,1), layerNum=self.layerNum, touchNum=3, callFun=function()
            if self:checkFightNoStart() then
                return
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSmallMapSD"
            local sDialog = acHhzfSmallMapSD:new()
            sDialog:init(self.layerNum + 1)
        end})
    
    local value = G_getCache(cacheKey) or 0
    if value and tonumber(value) == 1 then
        noBkg:setPositionY(sy+G_getH(noBkg))
        arrowSp:setRotation(180)
        self.smallMapBtn:setPositionY(G_getH(self.topBgSp)-60)
    else
        noBkg:setPositionY(sy)
        arrowSp:setRotation(0)
        self.smallMapBtn:setPositionY(G_getH(self.topBgSp)-160)
    end

    local bx = 50
    
    -- 寻怪
    G_addSp(self.uiLayer, ccp(G_SW-bx, 120), "ac_hhzf_fight_btn_search.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=function()
            if self:checkFightNoStart() then
                return
            end
            if self.findCd and self.findCd>0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_requestLater"),30)
                return
            end
            self.findCd = 3
            -- 查找范围内所有怪
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData2(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    local mList = sData.data.mlist or {}
                    local mLen = SizeOfTable(mList)
                    if mLen>0 then
                        self.findMonsterIdx = self.findMonsterIdx + 1
                        if self.findMonsterIdx>mLen then
                            self.findMonsterIdx = 1
                        end
                        local pos = mList[self.findMonsterIdx]
                        acHhzfVoApi:checkMove(pos[1], pos[2])
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_find_noFind"),30)
                        return
                    end
                end
            end

            local findDis = acHhzfVoApi:getCfg().searchScope
            local vo = acHhzfVoApi:getAcVo()
            local x1 = vo.x-findDis
            local y1 = vo.y-findDis
            local x2 = vo.x+findDis
            local y2 = vo.y+findDis
            socketHelper2:seawarserver_monster(realSwitchSubTab, x1,y1,x2,y2)
        end})

    -- 底部UI
    local upBkg = G_addSp(self.uiLayer, ccp(115.2,0), "ui22_bottomBg.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=function()end})
    -- 返回
    local backBtn = G_addSp(self.uiLayer, ccp(0,0), "ui22_btnBg.png", {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=4, callFun=function()
        local function sureFun()
            G_closeAllCommonDialog()
            acHhzfVoApi:showMainDialog(self.layerNum)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_fight_tip5"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end})
    local backIcon = G_addSp(backBtn, G_getC(backBtn), "ui22_btnPort1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})
    G_addOneEff(backIcon, G_getC(backIcon), 16, "ui22_btnEarth", {blendInfo = {GL_SRC_ALPHA, GL_ONE}})
    local backLb = G_addLb(backBtn, ccp(G_getW(backBtn)*0.5, 0), getlocal("coverFleetBack"), 18, {anchorCcp=ccp(0.5, 0)})
    -- 帮助
    local backBtn = G_addSp(self.uiLayer, ccp(150,15), "ac_hhzf_fight_btn_big_zn.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=4, callFun=function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfInfoSD"
        local td = acHhzfInfoSD:new()
        local titleStr = getlocal("ac_hhzf_fight_btn_zn")
        local params = {layerNum = layerNum+1, titleStr = titleStr, width = 540, height = 680}
        td:init(params)
    end})
    local backLb = G_addLb(backBtn, ccp(G_getW(backBtn)*0.5, 0), getlocal("ac_hhzf_fight_btn_zn"), 18, {anchorCcp=ccp(0.5, 0.5)})
    
    -- 战斗记录
    local backBtn = G_addSp(self.uiLayer, ccp(280,15), "ac_hhzf_fight_btn_big_log.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=4, callFun=function()
        if self:checkFightNoStart() then
            return
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                acHhzfVoApi:showFightLogDialog(self.layerNum+1)
            end
        end
        socketHelper2:seawarserver_getlist(realSwitchSubTab, 1)
    end})
    local backLb = G_addLb(backBtn, ccp(G_getW(backBtn)*0.5, 0), getlocal("ac_hhzf_fight_btn_zdjl"), 18, {anchorCcp=ccp(0.5, 0.5)})
    self.redSp_log = G_addSp(self.uiLayer, ccp(280+70-5, 15+70-5), "IconTip.png", {anchorCcp=ccp(1,1), childNum=5})
    self.redSp_log:setVisible(false)

    -- 迁城
    local moveBtn = G_addSp(self.uiLayer, ccp(410,15), "ac_hhzf_fight_btn_big_move.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=4, callFun=function()
        if self:checkFightNoStart() then
            return
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfUseMoveSD"
        local sDialog = acHhzfUseMoveSD:new()
        sDialog:init(self.layerNum + 1)
    end})
    local backLb = G_addLb(moveBtn, ccp(G_getW(moveBtn)*0.5, 0), getlocal("ac_hhzf_fight_btn_move"), 18, {anchorCcp=ccp(0.5, 0.5)})
    self.moveTimeBkg = G_addSp(moveBtn, ccp(G_getW(moveBtn)*0.5, 25), "ac_hhzf_fight_btn_lb_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    self.moveTimeLb = G_addLb(self.moveTimeBkg, G_getC(self.moveTimeBkg), "00:00:01", G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    -- 技能
    local skillBtn = G_addSp(self.uiLayer, ccp(520,15), "ac_hhzf_fight_btn_big_skill.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=4, callFun=function()
        if self:checkFightNoStart() then
            return
        end
        acHhzfVoApi:showUseSkill(self.layerNum+1)
    end})
    local backLb = G_addLb(skillBtn, ccp(G_getW(skillBtn)*0.5, 0), getlocal("ac_hhzf_fight_btn_skill"), 18, {anchorCcp=ccp(0.5, 0.5)})
    self.skillTimeBkg = G_addSp(skillBtn, ccp(G_getW(skillBtn)*0.5, 25), "ac_hhzf_fight_btn_lb_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    self.skillTimeLb = G_addLb(self.skillTimeBkg, G_getC(self.skillTimeBkg), "00:00:02", G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    self:showFleetSlotMiniPanel()
    self:addDirectionSign()

    self:tick()

    local function backFun(event,data)
        local tx = tonumber(data[1])
        local ty = tonumber(data[2])
        local fleetSlotTab = self:getAllAttackTankSlots()
        for k,v in pairs(fleetSlotTab) do
            if v.targetid[1]==tx and v.targetid[2]==ty then
                self:backTroops(v.slotId)
                return
            end
        end
    end
    self.backFun = backFun
    eventDispatcher:addEventListener("socket2.hhzf.fight.slotList",self.backFun)
end

function acHhzfMapUIVo:refreshSlotList()
    self:checkFleetSlotChange(true)
end

-- 初始化行军缩略信息面板
function acHhzfMapUIVo:initMiniFleetSlotLayer()
    if self.miniFleetSlotLayer==nil then
        -- 获取出征table 判断是否还有数据没显示
        self.fleetSlotTab = self:getAllAttackTankSlots()
        if self.fleetSlotTab==nil or SizeOfTable(self.fleetSlotTab)<1 then
            do return end
        end

        self.fleetSlotStatus = 1 -- 当前队列展示状态 0:缩起 1:展开 2:正在移动

        -- 收缩行军队列缩率面板
        local function pushMiniFleetFunc()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.miniFleetSlotLayer and tolua.cast(self.miniFleetSlotLayer,"LuaCCScale9Sprite") then
                if self.fleetSlotStatus == 1 then
                    print("hide")
                    self.fleetSlotStatus = 0
                    self.miniFleetSlotLayer:setVisible(false)
                    self.miniFleetSlotArrowSp:setRotation(0)
                else
                    print("show")
                    self.fleetSlotStatus = 1
                    self.miniFleetSlotArrowSp:setRotation(180)
                    self.miniFleetSlotLayer:setVisible(true)
                end
            end
        end

        self.miniFleetSlotTitleSp = LuaCCSprite:createWithSpriteFrameName("ui22_slot_title.png",pushMiniFleetFunc)
        if self.miniFleetSlotTitleSp == nil then
            do return end
        end
        self.miniFleetSlotTitleSp:setAnchorPoint(ccp(0,1))
        self.miniFleetSlotTitleSp:setPosition(0,G_VisibleSize.height-150)
        self.miniFleetSlotTitleSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.uiLayer:addChild(self.miniFleetSlotTitleSp,10)

        local titleLb = GetTTFLabel(getlocal("fleet_slot_title"),16)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(10,self.miniFleetSlotTitleSp:getContentSize().height/2)
        self.miniFleetSlotTitleSp:addChild(titleLb,1)

        self.miniFleetSlotArrowSp = CCSprite:createWithSpriteFrameName("ui22_slot_arrow.png")
        self.miniFleetSlotArrowSp:setPosition(self.miniFleetSlotTitleSp:getContentSize().width-self.miniFleetSlotArrowSp:getContentSize().width/2-10, self.miniFleetSlotTitleSp:getContentSize().height/2)
        self.miniFleetSlotArrowSp:setRotation(180)
        self.miniFleetSlotTitleSp:addChild(self.miniFleetSlotArrowSp,1)

        self.miniFleetSlotLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ui22_slot_bg.png",CCRect(16, 16, 1, 1),function()end)
        if self.miniFleetSlotLayer==nil then
            do return end
        end
        -- 一行数据的高度是41个像素
        local layerHeight = self:getFleetSlotCellHeight()*(#self.fleetSlotTab)
        -- 82是2行数据的最小高度，40是title的高度，5是下边空出来的地方
        -- layerHeight = layerHeight<92 and (92+40) or (layerHeight+40)
        local layerSize = CCSizeMake(246,layerHeight)
        self.miniFleetSlotLayer:setContentSize(layerSize)
        self.miniFleetSlotLayer:setAnchorPoint(ccp(0,1))
        self.miniFleetSlotLayer:setPosition(ccp(0,0))
        self.miniFleetSlotTitleSp:addChild(self.miniFleetSlotLayer,-1)

        -- 初始化行军队列的tableview
        self:initFleetSlotTableView()
    end
end

-- 1进攻，2捡资源，3返回
function acHhzfMapUIVo:getLeftTimeAndTotalTimeBySlotId(id)
    local fleetSlotTab = self:getAllAttackTankSlots()
    local attackVo
    for k,v in pairs(fleetSlotTab) do
        if v.slotId==id then
            attackVo=v
        end
    end
    if attackVo==nil then
        return 0,0
    end
    local totalTime,leftTime=0,0;
    if attackVo.isGather==self.STATE_back then
        totalTime=attackVo.bs-attackVo.st--回家
        leftTime=attackVo.bs-base.serverTime-2
    elseif attackVo.isGather==self.STATE_going then
        totalTime=attackVo.dist-attackVo.st--航行
        leftTime=attackVo.dist-base.serverTime-1
    elseif attackVo.isGather==self.STATE_wangCheng then
        -- 占领王城
        leftTime = base.serverTime-attackVo.gts
    elseif attackVo.isGather==self.STATE_caiji then
        totalTime=attackVo.ges-attackVo.gts--采资源
        leftTime=attackVo.ges-base.serverTime-1
    end
    leftTime = math.max(0, leftTime)
    return leftTime,totalTime
end

function acHhzfMapUIVo:getLeftResAndTotalResBySlotId(id)
    local fleetSlotTab = self:getAllAttackTankSlots()
    local attackVo;
    for k,v in pairs(fleetSlotTab) do
        if v.slotId==id then
            attackVo=v
        end
    end

    local vo = acHhzfVoApi:getAcVo()
    local scoutRes=vo.caijiSpeed
    local maxRes = attackVo.maxRes
    local nowRes=attackVo.res
    local time = base.serverTime-attackVo.gts
    
    if attackVo.bs==nil then
        if time and nowRes and scoutRes then
            nowRes=nowRes+scoutRes*time
        end
    end
    if nowRes and maxRes and nowRes>maxRes then
        nowRes = maxRes
    end
    return nowRes or 0, maxRes or 0    
end

function acHhzfMapUIVo:getAllAttackTankSlots()
    local attack = acHhzfVoApi:getAcVo().attack or {}
    local tb = {}
    for k,v in pairs(attack) do
        v.slotId = k
        if v.bs then
            v.isGather = 2 --返回中
        else
            if base.serverTime<v.dist then
                v.isGather = 1 --行进中
            else
                if v.city==1 then
                    v.isGather = 3 --占领王城
                elseif v.ges then
                    v.isGather = 4 -- 采集资源
                else
                    v.isGather = 5 --战斗中,状态异常
                end    
            end
        end
        if v.isGather==2 and v.bs-base.serverTime<0 then
            attack[k] = nil
        else
            table.insert(tb, v)
        end
    end
    return tb
end

-- 加速前进
function acHhzfMapUIVo:speed_goOn(slotId)
    local vo = acHhzfVoApi:getAcVo()
    local p3Num = vo.props.p3 or 0
    if p3Num<1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_item_no_have", {getlocal("ac_hhzf_item_name_p3")}),30)
        do return end
    end
    local function speedFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                self:refreshSlotList()
            end
        end
        socketHelper2:seawarserver_speed(realSwitchSubTab, slotId)
    end
    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_map_islane_dl_tips1"),nil,self.layerNum+1)
    acHhzfVoApi:showFightSpeedSD(self.layerNum+1, false, speedFun)
end

-- 加速返回
function acHhzfMapUIVo:speed_goBack(slotId)
    local vo = acHhzfVoApi:getAcVo()
    local p5Num = vo.props.p5 or 0
    if p5Num<1 then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30055"),30)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_item_no_have", {getlocal("ac_hhzf_item_name_p5")}),30)
        do return end
    end
    local function speedFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                self:refreshSlotList()
            end
        end
        socketHelper2:seawarserver_arrivebase(realSwitchSubTab, slotId)
    end
    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_map_islane_dl_tips1"),nil,self.layerNum+1)
    acHhzfVoApi:showFightSpeedSD(self.layerNum+1, true, speedFun)
end

-- 初始化行军缩略信息的tableview
function acHhzfMapUIVo:initFleetSlotTableView()
    local isMoved=false
    local layerNum = self.layerNum
    local function tvHandler(handler,fn,idx,cel)
        local fleetSlotTab = self:getAllAttackTankSlots()
        if fn=="numberOfCellsInTableView" then
            local num = SizeOfTable(fleetSlotTab)
            return num
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth = self.miniFleetSlotLayer:getContentSize().width
            local cellHeight = self:getFleetSlotCellHeight()
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            local cellWidth = self.miniFleetSlotLayer:getContentSize().width
            local cellHeight = self:getFleetSlotCellHeight()
            local travelIdx = idx 
            -- 获取出征table 判断是否还有数据没显示
            self.fleetSlotTab = fleetSlotTab
            -- 开始添加cell
            local cellTankSlot = self.fleetSlotTab[travelIdx+1]
            if cellTankSlot then  -- 出征
                local rect = CCRect(0, 0, 50, 50)
                local capInSet = CCRect(25, 25, 1, 1)
                local function cellClick()
                    PlayEffect(audioCfg.mouseClick)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    if cellTankSlot.isGather==self.STATE_wangCheng or cellTankSlot.isGather==self.STATE_caiji then
                        local px = cellTankSlot.targetid[1]
                        local py = cellTankSlot.targetid[2]
                        local cfg = acHhzfVoApi:getCfg()
                        if px==cfg.center[1] and py==cfg.center[2] then
                            local cw = acHhzfFightVoApi.cellW
                            local ch = acHhzfFightVoApi.cellH
                            local lw = acHhzfFightVoApi.mapW
                            local lh = acHhzfFightVoApi.mapH
                            acHhzfVoApi:checkMove2(cw*lw*0.5-cw, ch*lh*0.5-ch)
                        else
                            acHhzfVoApi:checkMove(px, py)    
                        end
                        do return end
                    end
                    
                    local lineInfo = acHhzfVoApi:getLineInfoByTroop(cellTankSlot)
                    if lineInfo and lineInfo.et - base.serverTime>0 then
                        local tx,ty = acHhzfVoApi:getGoToPos(lineInfo)
                        local cw = acHhzfFightVoApi.cellW
                        local ch = acHhzfFightVoApi.cellH
                        local px = math.ceil(tx/cw)
                        local py = math.ceil(ty/ch)
                        acHhzfVoApi:checkMove(px, py)
                    end
                end
                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(cellWidth-8, cellHeight-2))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setOpacity(1)
                backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                backSprie:setTag(1000+travelIdx)
                -- backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(backSprie,1)
                -- 状态图标size
                local iconWidth = 45
                local nameStr = ""
                
                local nameSize=G_getLS(15,12)
                local btnSize=G_getLS(20,13)
                
                local labName = GetTTFLabel(nameStr,nameSize)
                labName:setAnchorPoint(ccp(0.5,1))
                labName:setPosition(ccp(112,backSprie:getContentSize().height-3))
                backSprie:addChild(labName,3)
                local barName = "ui22_slot_bar1.png"
                local barBgName = "ui22_slot_barBg.png"
                -- local btnName = "ui22_slot_btn1.png"
                -- 采集或者协防状态
                if cellTankSlot.isGather==3 then
                    barName = "ui22_slot_bar4.png"
                elseif cellTankSlot.isGather==4 then
                    barName = "ui22_slot_bar2.png"
                end
                AddProgramTimer(backSprie,ccp(labName:getPositionX(),10),9,12,"",barBgName,barName,11,nil,nil,nil,16)
                local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
                moneyTimerSprite.statusLb = labName
                self.tickFleetTimer[travelIdx+1]=moneyTimerSprite

                local lefttime,totaletime = self:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                local time=GetTimeStrForFleetSlot(lefttime)
                local per = (totaletime-lefttime)/totaletime*100
                moneyTimerSprite:setPercentage(per)

                local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
                lbPer:setAnchorPoint(ccp(0.5,0.5))
                lbPer:setPosition(moneyTimerSprite:getContentSize().width/2,moneyTimerSprite:getContentSize().height/2)
                lbPer:setFontSize(16)
                local iconSp -- 状态图标
                local processItem
                if cellTankSlot.isGather==self.STATE_caiji then
                    -- 采集中
                    iconSp = CCSprite:createWithSpriteFrameName("ac_hhzf_item_p4.png")
                    iconSp:setTag(100+self.STATE_caiji)
                    local nowRes,maxRes = self:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                    local per = nowRes/maxRes*100
                    moneyTimerSprite:setPercentage(per)
                    labName:setString(getlocal("fleet_slot_state_gather"))
                    -- lbPer:setString(getlocal("scheduleChapter",{FormatNumber(nowRes),FormatNumber(maxRes)}))\
                    lbPer:setString(time)
                    local function backTouch()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        self:backTroops(cellTankSlot.slotId)
                    end
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(2),backTouch)
                elseif cellTankSlot.isGather==self.STATE_wangCheng then
                    -- 王城
                    iconSp = CCSprite:createWithSpriteFrameName("ac_hhzf_fight_dl_icon_wczs.png")
                    iconSp:setTag(100+self.STATE_wangCheng)
                    labName:setString(getlocal("ac_hhzf_map_islane_dl_tips2"))
                    moneyTimerSprite:setPercentage(100)
                    lbPer:setString("")

                    local function backTouch()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local function backFun()
                        print("back...", cellTankSlot.isGather)
                            local function realSwitchSubTab(fn,data)
                                local ret,sData=base:checkServerData2(data)
                                if ret==true and sData.data then
                                    acHhzfVoApi:updateSpecialData(sData.data)
                                    self:refreshSlotList()
                                end
                            end
                            socketHelper2:seawarserver_back(realSwitchSubTab, cellTankSlot.slotId)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_map_islane_dl_tips3"),nil,layerNum+1)
                    end
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(2),backTouch)
                elseif cellTankSlot.isGather==self.STATE_back then
                    --情况5 返航的时候
                    local function touch1()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        
                        self:speed_goBack(cellTankSlot.slotId)
                    end
                    iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                    iconSp:setTag(100+self.STATE_back)
                    nameStr = getlocal("fleet_slot_state_back")
                    labName:setString(nameStr)
                    lbPer:setString(time)
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),touch1)
                --情况6 部队前行中
                else
                    local function touch1()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end 

                        self:speed_goOn(cellTankSlot.slotId)
                    end
                    if lefttime<=0 then
                        iconSp=CCSprite:createWithSpriteFrameName("ad_fight_icon.png")
                        iconSp:setTag(100+self.STATE_going)
                        nameStr = getlocal("allianceDomain_war_fighting")
                        labName:setString("")
                        lbPer:setString(nameStr)
                        lbPer:setAnchorPoint(ccp(0.5,0.5))
                        lbPer:setPosition(moneyTimerSprite:getContentSize().width/2+13,moneyTimerSprite:getContentSize().height/2)
                        processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),function()
                            --如果当前时间大于返回时间，主动调下后端返回
                            local function realSwitchSubTab(fn,data)
                                local ret,sData=base:checkServerData2(data)
                                if ret==true and sData.data then
                                    print("如果当前时间大于返回时间，主动调下后端返回")
                                    acHhzfVoApi:updateSpecialData(sData.data)
                                    self:refreshSlotList()
                                end
                            end
                            processItem:setEnabled(false)
                            socketHelper2:seawarserver_attackBack(realSwitchSubTab, cellTankSlot.slotId, cellTankSlot.targetid, playerVoApi:getUid())
                        end)
                        -- processItem:setEnabled(false)
                    else
                        iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                        iconSp:setTag(100+self.STATE_going)
                        nameStr = "("..cellTankSlot.targetid[1]..","..cellTankSlot.targetid[2]..")"
                        labName:setString(nameStr)
                        lbPer:setString(time)
                        processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),touch1)
                    end
                end
                local iconScale = iconWidth/iconSp:getContentSize().width
                iconSp:setScale(iconScale)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(-2,backSprie:getContentSize().height/2))
                backSprie:addChild(iconSp,3)
                self.tickFleetIcon[travelIdx+1]=iconSp

                local iconBgSp = CCSprite:createWithSpriteFrameName("ui22_slot_iconbg.png")
                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2,iconSp:getPositionY())
                backSprie:addChild(iconBgSp,2)

                if processItem then
                    local processMenu = CCMenu:createWithItem(processItem)
                    processMenu:setPosition(ccp(backSprie:getContentSize().width-processItem:getContentSize().width/2+1,backSprie:getContentSize().height/2))
                    processMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                    backSprie:addChild(processMenu,3)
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
    local tvWidth = self.miniFleetSlotLayer:getContentSize().width
    local tvHeight = self.miniFleetSlotLayer:getContentSize().height
    local hd = LuaEventHandler:createHandler(tvHandler)
    self.miniFleetSlotTv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.miniFleetSlotTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.miniFleetSlotTv:setAnchorPoint(ccp(0,0))
    self.miniFleetSlotTv:setPosition(ccp(0,0))
    self.miniFleetSlotLayer:addChild(self.miniFleetSlotTv)
    self.miniFleetSlotTv:setMaxDisToBottomOrTop(0)

end

function acHhzfMapUIVo:backTroops(slotId)
    local function backFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                self:refreshSlotList()
            end
        end
        socketHelper2:seawarserver_back(realSwitchSubTab, slotId)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_map_islane_dl_tips3"),nil,self.layerNum+1)
end

-- 根据tableview的行数调整背景size
function acHhzfMapUIVo:resetFleetSlotLayerSize()
    if self.miniFleetSlotTv~=nil then
        -- 获取出征table 判断是否还有数据没显示
        self.fleetSlotTab = self:getAllAttackTankSlots()
        local fleetSlotLen = SizeOfTable(self.fleetSlotTab)
        if self.fleetSlotTab==nil or fleetSlotLen<1 then
            do return end
        end
        -- 行数据的高度是46个像素
        local layerHeight = self:getFleetSlotCellHeight()*fleetSlotLen
        -- 刷新tv的position
        -- 46是1行数据的最小高度，40是title的高度
        if layerHeight<=self:getFleetSlotCellHeight() then
            layerHeight = self:getFleetSlotCellHeight()
        end
        
        local layerSize = CCSizeMake(self.miniFleetSlotLayer:getContentSize().width,layerHeight)
        print("resetSize",layerSize.width,layerSize.height)
        -- 修改面板size
        self.miniFleetSlotLayer:setContentSize(layerSize)
        -- 修改tableview的size
        self.miniFleetSlotTv:setViewSize(CCSizeMake(layerSize.width,layerSize.height))
        self.miniFleetSlotTv:setPosition(0,0)
        self.miniFleetSlotTv:recoverToRecordPoint(ccp(0,0))
    end
end

-- 重新加载行军队列的tableview
function acHhzfMapUIVo:clearFleetSlotTv()
    self.tickFleetIcon={}
    self.tickFleetTimer={}
    self.fleetSlotTab={}
    self.fleetSlotTab=self:getAllAttackTankSlots()
    if self.miniFleetSlotTv then
        self.miniFleetSlotTv:reloadData()
    end
end

-- 每秒刷新行军队列每一行的状态
function acHhzfMapUIVo:refreshFleetSlotTimer()
    for k,v in pairs(self.tickFleetTimer) do
        local isGather = self.fleetSlotTab[k].isGather
        local lefttime,totletime=self:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId)
        local time=GetTimeStrForFleetSlot(lefttime)
        if isGather==self.STATE_caiji then
            if self.tickFleetIcon[k]:getTag()~=100+self.STATE_caiji then
                self:clearFleetSlotTv()
            end
            local nowRes,maxRes=self:getLeftResAndTotalResBySlotId(self.fleetSlotTab[k].slotId)
            local per=nowRes/maxRes
            v:setPercentage(per*100)
            local totleRes=maxRes
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            lbPer:setString(time)
        elseif isGather==self.STATE_wangCheng then
            if self.tickFleetIcon[k]:getTag()~=100+self.STATE_wangCheng then
                self:clearFleetSlotTv()
            end
            v:setPercentage(100)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            lbPer:setString(time)
        -- 返航
        elseif isGather==self.STATE_back then
            if self.tickFleetIcon[k]:getTag()~=100+self.STATE_back then
                self:clearFleetSlotTv()
            end
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            lbPer:setString(time)
            if lefttime<=1 then
                local attack = acHhzfVoApi:getAcVo().attack or {}
                table.remove(attack, k)
                print("remove...sd..", k)
                self:clearFleetSlotTv()
            end
        -- 前进
        else
            if self.tickFleetIcon[k]:getTag()~=100+self.STATE_going then
                self:clearFleetSlotTv()
                do return end
            end
            if lefttime<=0 then
                local xxId = self.fleetSlotTab[k].slotId
                -- print("cccc....", xxId, self.reqList1[xxId], self.reqList2[xxId])
               -- if self.reqList1[xxId]==nil then
                    
               --  else
                if self.reqList2[xxId]==nil then
                    self.reqList2[xxId] = base.serverTime
                elseif base.serverTime - self.reqList2[xxId] < 2 then
                    self.reqList2[xxId] = self.reqList2[xxId] + 1
                elseif base.serverTime - self.reqList2[xxId] >= 2 then
                    self.reqList2[xxId] = base.serverTime
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData2(data)
                        if ret==true then
                            acHhzfVoApi:updateSpecialData(sData.data)
                            self:clearFleetSlotTv()
                        end
                    end
                    print("error...如果当前时间大于返回时间，主动调下后端返回")
                    socketHelper2:seawarserver_attackBack(realSwitchSubTab, self.fleetSlotTab[k].slotId, self.fleetSlotTab[k].targetid, playerVoApi:getUid())
                end
            else
                local per=(totletime-lefttime)/totletime*100
                v:setPercentage(per)
                local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
                lbPer:setString(time)
            end
        end
    end
end

-- 检查是否显示行军队列缩略信息
function acHhzfMapUIVo:checkFleetSlotChange(isUpdate)
    if self.showMiniFleetSlotFlag==true then
        self.fleetSlotTab = self:getAllAttackTankSlots()
        -- 如果没有行军队列，则移除掉tableview和面板
        if self.fleetSlotTab==nil or SizeOfTable(self.fleetSlotTab)<1 then
            if self.miniFleetSlotTv~=nil then
                self.miniFleetSlotTv:removeFromParentAndCleanup(true)
                self.miniFleetSlotTv = nil
            end
            if self.miniFleetSlotLayer~=nil then
                self.miniFleetSlotLayer:removeFromParentAndCleanup(true)
                self.miniFleetSlotLayer = nil
            end
            if self.miniFleetSlotTitleSp~=nil then
                self.miniFleetSlotTitleSp:removeFromParentAndCleanup(true)
                self.miniFleetSlotTitleSp = nil
                self.miniFleetSlotArrowSp = nil
            end
            do return end
        end
        self:initMiniFleetSlotLayer()
        local oneH = acHhzfMapUIVo:getFleetSlotCellHeight()
        if G_getH(self.miniFleetSlotLayer)~=oneH*SizeOfTable(self.fleetSlotTab) then
            isUpdate = true
        end
        if SizeOfTable(self.fleetSlotTab)~=SizeOfTable(self.tickFleetTimer) or isUpdate==true then
            self:clearFleetSlotTv()
            -- 重新设置面板和tableview的位置，后面必须跟reloadData()方法
            self:resetFleetSlotLayerSize()
            if self.miniFleetSlotTv then
                self.miniFleetSlotTv:reloadData()
            end
            do return end
        else
            self:refreshFleetSlotTimer()
        end
    end
end

-- 显示左上角的行军路线缩略信息
function acHhzfMapUIVo:showFleetSlotMiniPanel()
    self:initMiniFleetSlotLayer()
    self.showMiniFleetSlotFlag = true
    if self.miniFleetSlotTitleSp~=nil and tolua.cast(self.miniFleetSlotTitleSp,"LuaCCSprite") then
        self.miniFleetSlotTitleSp:setVisible(true)
    end
end

-- 隐藏左上角的行军路线缩略信息
function acHhzfMapUIVo:hideFleetSlotMiniPanel()
    self.showMiniFleetSlotFlag = false
    if self.miniFleetSlotTitleSp~=nil and tolua.cast(self.miniFleetSlotTitleSp,"LuaCCSprite") then
        self.miniFleetSlotTitleSp:setVisible(false)
    end
end

function acHhzfMapUIVo:getFleetSlotCellHeight()
    return 46
end

-- 检查是否未开始战斗
function acHhzfMapUIVo:checkFightNoStart()
    print("ffff...", self.isFighting, acHhzfVoApi:curFightState())
    if self.isFighting==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_no_start_tips"),30)
        return true
    end
    return false
end

-- 世界地图上的方向标
function acHhzfMapUIVo:addDirectionSign()
    
    local function onDirectSign()
        local vo = acHhzfVoApi:getAcVo()
        acHhzfVoApi:checkMove(vo.x, vo.y)
        -- 方向标在屏幕内，不显示
        if self.m_directSign~=nil then
            self.m_directSign:setVisible(false)
        end
    end
    if self.m_directSign==nil then
        self.m_directSign = LuaCCSprite:createWithSpriteFrameName("directionSign.png",onDirectSign)
        self.m_directSign:setScale(1.2)
        self.m_directSign:setAnchorPoint(ccp(1,0.5))
        self.m_directSign:setPosition(ccp(self.uiLayer:getContentSize().width,self.uiLayer:getContentSize().height/2))
        self.m_directSign:setTouchPriority(-(self.layerNum-1)*20-10)
        self.m_directSign:setTag(3001)
        self.uiLayer:addChild(self.m_directSign,1000)
        
        local fontSize = 16
        -- 方向标按钮上有个距离显示的label
        self.m_distanceLabel = GetTTFLabel("0"..getlocal("main_ui_direction_nautical_mile"),fontSize)
        self.m_distanceLabel:setAnchorPoint(ccp(0.5,0.5))
        self.m_distanceLabel:setPosition(ccp(self.m_directSign:getContentSize().width*0.6,self.m_directSign:getContentSize().height/2))
        self.m_distanceLabel:setTag(3002)
        self.m_directSign:addChild(self.m_distanceLabel,1)
        -- 刚添加不显示方向标
        self.m_directSign:setVisible(false)
        self.m_directSign:setPosition(ccp(0,10000))
    end
end

-- 拖动世界地图，方向标跟着动
function acHhzfMapUIVo:directSignMove(cx, cy, px, py)
    local vo = acHhzfVoApi:getAcVo()
    -- 如果方向标为空，或者还没有添加方向标则返回
    if self.m_directSign==nil or self.m_haveAddDirectSign == false then
        return
    end
    -- 移动地图数，判断基地在不在视野内，在视野内则隐藏方向标
    local mapCellVo = acHhzfVoApi:getFightVoApi():getMapCellVo()
    if mapCellVo:checkMapCell2(vo.x, vo.y) then
        self.m_directSign:setVisible(false)
        self.m_directSign:setPosition(ccp(0,10000))
        return
    else
        self.m_directSign:setVisible(true)
    end
    local distanceX = cx-px
    local distanceY = cy-py
    -- 绝对值 Y / X
    local tanYX = distanceY / distanceX
    local atan = math.atan
    local deg = math.deg
    -- 旋转弧度
    local radian = atan(tanYX)
    -- 转换成旋转角度
    local angle = deg(radian)
    angle = angle*-1
    if distanceX>0 then
        angle = angle+180
    end
    -- 旋转方向标
    if self.m_directSign then
        self.m_directSign:setRotation(angle)
    end
    local maxX = G_SW
    local minX = 0
    local maxY = G_SH-200
    local minY = 300
    -- 计算方向标在mainUI中的位置
    local posX = 0
    local posY = 0
    -- 视野在左上角
    if angle >= 0 and angle < 90 then
        -- 0~45
        if angle >= 0 and angle < 45 then
            posX = maxX
            posY = (maxY+98)/2 - (angle/90)*(maxY-minY)
        -- 45~90
        else
            posX = maxX/2 + ((90-angle)/90)*maxX
            posY = minY
        end

    -- 视野在右上角
    elseif angle >= 90 and angle < 180 then
        -- 90~135
        if angle >= 90 and angle < 135 then
            posX = ((135-angle)/90)*maxX
            posY = minY
        -- 135~180
        else
            posX = minX
            posY = (maxY+98)/2 - ((180-angle)/90)*(maxY-minY)
        end

    -- 视野在左下角
    elseif angle >= -90 and angle < 0 then
        -- -90~-45
        if angle >= -90 and angle < -45 then
            posX = maxX/2 + ((90+angle)/90)*maxX
            posY = maxY
        -- -45~0
        else
            posX = maxX
            posY = (maxY+98)/2 + ((-angle)/90)*(maxY-minY)
        end

    -- 视野在右下角
    elseif angle >= 180 and angle <= 270 then
        -- 180~-225
        if angle >= 180 and angle < 225 then
            posX = minX
            posY = (maxY+98)/2 + ((angle-180)/90)*(maxY-minY)
        -- 225~-270
        else
            posX = ((45-(270-angle))/90)*maxX
            posY = maxY
        end
    end
    -- UI上方与下方都有方框 设置最大最小y
    if posY > maxY then
        posY = maxY
    end
    if posY < minY then
        posY = minY
    end
    -- print("posX,posY",posX,posY)
    --设置方向标位置
    self.m_directSign:setPosition(ccp(posX,posY))
    local floor = math.floor
    local sqrt = math.sqrt
    local pow = math.pow
    -- 计算直线距离
    local distance = floor(sqrt(pow(cx-px,2)+pow(cy-py,2)))
    self.m_distanceLabel:setString(distance..getlocal("main_ui_direction_nautical_mile"))
    if posX < maxX/2 then
        self.m_distanceLabel:setFlipY(true)
        self.m_distanceLabel:setFlipX(true)
    else
        self.m_distanceLabel:setFlipY(false)
        self.m_distanceLabel:setFlipX(false)
    end
end


function acHhzfMapUIVo:refreshSlotList()
    -- 进攻完成前端需要请求刷新队列信息，比如采集，后端不会推过来， 比如攻打失败，不会推back，需要自己获取信息
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            acHhzfVoApi:updateSpecialData(sData.data)
            self:clearFleetSlotTv()
        end
    end
    socketHelper2:seawarserver_getattack(requestCallBack)
end