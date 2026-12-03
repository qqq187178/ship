-- 活动 幻海争锋
acHhzfFightVoApi = {}
function acHhzfFightVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.reqing = false --是否正在请求中
    self.rect = nil
    self.socketFlag = nil --socket2连接标识
    self.socketInfo = nil -- socket2的ip和端口
    self.refreshCd = 2 --拖动地图请求数据的CD
    self.mapW=50 --地图宽100格子
    self.mapH=50 --地图高100格子
    self.cellW=172 --格子大小
    self.cellH=110
    self.mapDataLastTime = base.serverTime-self.refreshCd
    self.moveEffTb = {} --搬家特效列表，附近有人搬家，等刷完地图后播放传送轨道特效
    self.moveTs = 0 --上一次迁城的时间戳，需要走个cd，等上次迁城特效播放完在播

    require "luascript/script/netapi/socketHelper2"
    return nc
end

-- 退出该功能，断开socket2连接
function acHhzfFightVoApi:removeSocket2()
    if self.socketFlag == true then
        self.socketFlag = nil
        socketHelper2:disConnect()
        socketHelper2:dispose()
    end
end

function acHhzfFightVoApi:dispose()
    self.moveEffTb = {}
    self:removeSocket2()
    self.reqing = false
    self.rect = nil
    self.socketFlag = nil
    self.socketInfo = nil
    self.mapCellVo=nil
end

function acHhzfFightVoApi:initData(mapCellVo, mapBuildVo, uiLayer, layerNum, mapUIVo, mapLineVo)
    self.mapCellVo = mapCellVo
    self.mapBuildVo = mapBuildVo
    self.uiLayer = uiLayer
    self.layerNum = layerNum
    self.mapUIVo = mapUIVo
    self.mapLineVo = mapLineVo

    -- self.testTime = base.serverTime+10
end

function acHhzfFightVoApi:getMapCellVo()
    return self.mapCellVo
end

function acHhzfFightVoApi:getMapUiVo()
    return self.mapUIVo
end

function acHhzfFightVoApi:getBuildVo()
    return self.mapBuildVo
end

function acHhzfFightVoApi:checkMove(xIdx, yIdx)
    local sx = xIdx*self.cellW-self.cellW*0.5
    local sy = yIdx*self.cellH-self.cellH*0.5
    self.mapCellVo:checkMove(G_SW*0.5-sx, G_SH*0.5-sy, true, true)
end

function acHhzfFightVoApi:checkMove2(sx, sy)
    self.mapCellVo:checkMove(G_SW*0.5-sx, G_SH*0.5-sy, true, true)
end

function acHhzfFightVoApi:tick()
    local timeCd = base.serverTime-self.mapDataLastTime
    if self.rect and self.reqing==false and timeCd>self.refreshCd then
        self:refreshMap(self.rect)
    end
    if timeCd>12 then
        -- 如果12都没有请求回来，放开请求
        self.reqing = false
    end
    self:checkTipsPanel()
end

function acHhzfFightVoApi:checkTipsPanel()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()

    local function showTips(lastTime, idx, type)
        if self.tipsPanel==nil then
            local cdTime = cfg.mapElemtList[5][1].d/60
            local descStr = getlocal("ac_hhzf_main_fight_refresh_tips"..type, {idx, cdTime, lastTime})
            self.tipsPanel = G_addScale9Sp(self.uiLayer, ccp(G_SW-10, G_SH-300), "ac_hhzf_panel_bkg.png", CCRect(100, 50, 1, 1), CCSizeMake(400, G_getLS(160,200)), {anchorCcp=ccp(1,0.5), childNum=10})
            local dw = G_getW(self.tipsPanel)
            local dh = G_getH(self.tipsPanel)
            G_addSp(self.tipsPanel, ccp(0, dh*0.5), "ac_hhzf_ui_build5.png", {anchorCcp=ccp(0,0.5), scale=0.41})
            G_addLb(self.tipsPanel, ccp(dw*0.5+30, dh-20), getlocal("ac_hhzf_map_islane_5"), 20, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(101,227,254)})
            G_addWrapLb(self.tipsPanel, ccp(120, G_getLS(66,88)), descStr, G_getLS(20,16), 275, {anchorCcp=ccp(0, 0.5), lbType="center", tag=101})

            local function closeFun()
                self.tipsPanel:setVisible(false)
            end
            local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil)
            closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
            local closeBtn = CCMenu:createWithItem(closeBtnItem)
            closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            closeBtn:setPosition(G_getW(self.tipsPanel)-32, G_getH(self.tipsPanel)-10)
            self.tipsPanel:addChild(closeBtn)

            -- 每次刷怪通知下服务器，帮触发
            if type==2 then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData2(data)
                    if ret==true and sData.data then
                        acHhzfVoApi:updateSpecialData(sData.data)
                    end
                end
                socketHelper2:seawarserver_refresh(realSwitchSubTab, idx)
            end
        else
            local descLb = tolua.cast(self.tipsPanel:getChildByTag(101),"CCLabelTTF")
            if descLb then
                local cdTime = cfg.mapElemtList[5][1].d/60
                local descStr = getlocal("ac_hhzf_main_fight_refresh_tips"..type, {idx, cdTime, lastTime})
                descLb:setString(descStr)
            end
        end
    end

    if self.uiLayer then
        local timeTb = {}
        for k,v in pairs(cfg.timeMine) do
            local numCfg=cfg.timeMineRP
            for i=1,numCfg[1] do
                local timeNum = v+(i-1)*numCfg[2]
                table.insert(timeTb, timeNum)
            end
        end

        local isShow = false
        for k,v in pairs(timeTb) do
            local lastTime = vo.ast + v - base.serverTime
            -- lastTime=self.testTime-base.serverTime
            if lastTime>0 and lastTime<11 then
                -- 提前3秒显示即将出现面板
                showTips(lastTime, k, 1)
                do return end
            elseif lastTime<0 and lastTime>-5 then
                -- 提前3秒显示已经刷新面板
                showTips(lastTime, k, 2)
                do return end
            end
        end
        if self.tipsPanel then
            self.tipsPanel:removeFromParentAndCleanup(true)
            self.tipsPanel = nil
        end
    end
end

function acHhzfFightVoApi:setMoveEff(newKey, baseMove)
    table.insert(self.moveEffTb, {newKey=newKey, moveEffId=baseMove})
end

-- 获取地图数据
function acHhzfFightVoApi:refreshMap(rect)
    print("刷新地图。。。。。", rect, self.mapDataLastTime , base.serverTime, self.reqing)

    self.rect = rect
    if base.serverTime-self.mapDataLastTime < self.refreshCd or self.reqing==true then
        do return end
    end
    self.reqing = true
    local function requestCallBack(fn,data)
        if data and data ~= "" then
            local ok, _xx = pcall(G_Json.decode, data)
            if ok then
                local ret,sData=base:checkServerData2(data)
                if ret==true then
                    self.mapDataLastTime = base.serverTime
                    self.reqing = false
                    acHhzfVoApi:updateSpecialData(sData.data)
                    self:updateMapCell(sData.data.map, true)
                    self.mapLineVo:mapMoveCheck()

                    for k,v in pairs(self.moveEffTb) do
                        self.mapBuildVo:moveBuilding(v.newKey, v.moveEffId)
                    end
                    self.moveEffTb = {}
                end
            else
                print("JSON解析失败:", data)
                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("JSON faile"..data),30)
                do return end
            end
        else
            print("服务器返回空或无效数据")
            do return end
        end
        
    end
    local function realSocket()
        socketHelper2:seawarserver_getmap(requestCallBack,self.rect)
        self.rect = nil
    end
    self:checkNeedConnectSocket2(realSocket)
end

-- 拉取玩家信息
function acHhzfFightVoApi:getUserInfo(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            acHhzfVoApi:updateSpecialData(sData.data)
            if callBack then
                callBack()
            end
        end
    end
    local function realSocket()
        socketHelper2:seawarserver_userinfo(requestCallBack)
    end
    self:checkNeedConnectSocket2(realSocket)
end

function acHhzfFightVoApi:checkNeedConnectSocket2(callBack)
    if self.socketFlag == true then
        if callBack then
            callBack()
        end
    else
        local function connectHandler(...)
            print("幻海争锋 成功连接socket2!")
            self.socketFlag = true
            if callBack then
                callBack()
            end
        end
        local vo = acHhzfVoApi:getAcVo()
        if vo.host and vo.port then
            socketHelper2:socketConnect(vo.host, vo.port, connectHandler)
        else
            -- G_showTipsDialog(getlocal("ac_hhzf_socketPrompt1"))
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    local vo = acHhzfVoApi:getAcVo()
                    socketHelper2:socketConnect(vo.host, vo.port, connectHandler)
                end
            end
            socketHelper:seawar_crossinit(realSwitchSubTab)
        end
    end
end

function acHhzfFightVoApi:getMapPosByCellPos(xIdx, yIdx)
    return xIdx*self.cellW-self.cellW*0.5, yIdx*self.cellH-self.cellH*0.5
end

-- 根据推送更新
function acHhzfFightVoApi:messagePush(pushInfo)
    -- message.CB={x=user.x,y=user.y}  创建主基地 data.CB 
    -- message.AT  进攻   BM  搬家   REFMAP 刷新地块   BACK  回家   NEW  批量增加矿点或者显示矿点 dlid 删除线
    print("获取推送...")
    G_dayin(pushInfo)
    local vo = acHhzfVoApi:getAcVo()
    if pushInfo.AT then
        -- pushInfo.AT.set = pushInfo.AT.et
        pushInfo.AT.et = pushInfo.AT.et-1 --服务器时间返回会比到达时间提前1秒，比如出发队列et是19000，推送的返回是18999
        self:updateOneTroopLine(pushInfo.AT)

        -- local oid = pushInfo.AT.oid or 0
        -- local uid = pushInfo.AT.uid or 0
        -- local myId = playerVoApi:getUid()
        -- if myId==oid or myId==uid then
        --     G_setCache("ac_hhzf_fight_log_redTip", "1")
        -- end
    end
    if pushInfo.BACK then
        -- pushInfo.BACK.set = pushInfo.BACK.et
        if tonumber(pushInfo.BACK.uid)==playerVoApi:getUid() then
            if self.mapUIVo and self.mapUIVo.refreshSlotList then
                self.mapUIVo:refreshSlotList()
            end
            -- local attack = acHhzfVoApi:getAcVo().attack or {}
            -- for k,v in pairs(attack) do
            --     if v.cid==pushInfo.BACK.cid then
            --         v.bs = pushInfo.BACK.et-2
            --         self:checkMapCell()
            --     end
            -- end

            -- 与上面注释代码功能一致，唯一区别，需要重新请求玩家信息以更新玩家战斗拉回家的资源
            -- acHhzfFightVoApi:getUserInfo(function()
            --     self:checkMapCell()
            -- end)
        end
        self:updateOneTroopLine(pushInfo.BACK)
    end
    if pushInfo.REFMAP then
        local info = pushInfo.REFMAP
        print("REFMAP....")
        if self.mapCellVo:checkMapCell(info.id) then
            local findKey = self:getKeyById(pushInfo.REFMAP.id)
            if info.type==0 then
                -- 删除地块
                self.mapBuildVo:removeCell(findKey)
            else
                pushInfo.REFMAP.findKey = findKey
                self.mapBuildVo:refreshMap2(pushInfo.REFMAP)
            end
        end
    end
    if pushInfo.dlid then
        self.mapLineVo:removeOneLine(pushInfo.dlid)
        self:checkMapCell()
    end
    if pushInfo.NEW then
        local idTb = pushInfo.NEW[1]
        local type = tonumber(pushInfo.NEW[2])
        local level = tonumber(pushInfo.NEW[3])
        local time = tonumber(pushInfo.NEW[4]) or "0"

        local newTb = {}
        for k,v in pairs(idTb) do
            if self.mapCellVo:checkMapCell(v) then
                local info = {
                    v, 
                    (tonumber(v)%self.mapH)-1,
                    (math.ceil(tonumber(v)/self.mapW))-1,
                    type, 
                    level, 
                    0,
                    0, 
                    "", 
                    "", 
                    time, 
                    "0", 
                    "0", 
                    "", 
                    {}, 
                    0,
                    0,
                    "",
                    "",
                    0,
                    {}
                }
                -- local info = {
                --     voId = v, --地图唯一的id
                --     x = tonumber(v)%self.mapH,
                --     y = math.ceil(tonumber(v)/self.mapW),
                --     type = type, --地图类型 主基地是100
                --     level = level, --玩家等级
                --     oid = 0, --玩家uid
                --     name = "", --玩家名字
                --     power = "", --战力
                --     protect = time, --特殊矿过期时间
                --     rank = "0", --军衔 
                --     pic = "0", --头像
                --     alliance = "", --军团名字
                --     troopsTb = {}, --矿点守军
                --     rob = 0, --被采集资源
                --     skinId = 0, --基地皮肤
                --     apic = "", ----头像框
                --     bpic = "", --挂件
                --     basewall = 0, --基地围墙
                --     dropRes = {}, --是否有掉落资源
                -- }

                table.insert(newTb, info)
                local bx = info[2]*self.cellW-self.cellW*0.5
                local by = info[3]*self.cellH-self.cellH*0.5
                G_addOneEff(self.mapCellVo.cellLayer, ccp(bx, by), 10, "ac_hhzf_map_build5_effb", {anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
            end
        end
        if SizeOfTable(newTb)>0 then
            self:updateMapCell(newTb)
        end
    end
    if pushInfo.BM then
        if pushInfo.BM.oid==playerVoApi:getUid() then
            -- 自己搬家推送不处理，搬家的时候有处理
            do return end
        end
        local baseMove = pushInfo.BM.basemove --搬家特效
        local omid = pushInfo.BM.omid;
        local mid = pushInfo.BM.mid;
        local inScreenOld = self.mapCellVo:checkMapCell(omid)
        local inScreenNew = self.mapCellVo:checkMapCell(mid)
        print("搬家...",inScreenOld , inScreenNew)
        if inScreenOld or inScreenNew then
            local oldKey = self:getKeyById(omid)
            local newKey = self:getKeyById(mid)
            -- 如果搬到视野外，删除视野内
            if inScreenNew==false then
                self.mapBuildVo:removeCell(oldKey)
            else
                local vo = acHhzfVoApi:getAcVo()
                -- acHhzfVoApi:checkMove(vo.x, vo.y)
                acHhzfVoApi:refreshCurMapUi()
                table.insert(self.moveEffTb, {newKey=newKey, moveEffId=baseMove})
                -- self.mapBuildVo:moveBuilding(newKey, baseMove)
            end
        end
    end

    if pushInfo.CITY then
        -- 王城易主，被别人占领
        vo.win = pushInfo.CITY.oid
        self.mapCellVo:refreshWcHead()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                acHhzfVoApi:updateSpecialData(sData.data)
                self.mapUIVo:clearFleetSlotTv()
            end
        end
        -- 占领者不是自己，自己有队列在王城，重新刷新队列
        if pushInfo.CITY.oid and pushInfo.CITY.oid~=playerVoApi:getUid() then
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            if vo.attack and SizeOfTable(vo.attack)>0 then
                for k,v in pairs(vo.attack) do
                    if v and v.targetid then
                        if v.targetid[1]==cfg.center[1] and v.targetid[2]==cfg.center[2] then
                            socketHelper2:seawarserver_getattack(requestCallBack)
                            G_setCache("ac_hhzf_fight_log_redTip", "1")
                        end
                    end
                end
            end
        end
    end
end

function acHhzfFightVoApi:getKeyById(mid)
    local x = (tonumber(mid)%self.mapH)-1
    local y = (math.ceil(tonumber(mid)/self.mapW))-1
    return x.."-"..y
end

-- 更新行军线
function acHhzfFightVoApi:updateOneTroopLine(lineInfo)
    local function updateLine(linfo)
        self.mapLineVo:updateOneTroopLine(linfo)
        self:checkMapCell()
    end
    local vo = acHhzfVoApi:getAcVo()
    if lineInfo.lid == nil then
        lineInfo.lid = 100000 + math.random(100,99999)
        -- 没有lid直接新加线，这个线不会在更新状态，比如5秒以内行军线，不能加速
        updateLine(lineInfo)
        return
    end
    for k,v in pairs(vo.lines) do
        if v.lid==lineInfo.lid or v.lid==lineInfo.lid then
            local newLineVo = v
            for k2,v2 in pairs(lineInfo) do
                newLineVo[k2] = v2
            end
            updateLine(newLineVo)
            return
        end
    end
    updateLine(lineInfo)
end

-- 更新地块信息
function acHhzfFightVoApi:updateMapCell(dataTb, isAll)
    self.mapBuildVo:refreshMap(dataTb, isAll)
end

-- 重置行军线面板
function acHhzfFightVoApi:checkMapCell()
    self.mapUIVo:clearFleetSlotTv()
end

