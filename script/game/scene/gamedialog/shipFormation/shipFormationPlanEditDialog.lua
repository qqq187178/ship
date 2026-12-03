
shipFormationPlanEditDialog=commonDialog:new()

function shipFormationPlanEditDialog:new(layerNum,shipId,planId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.seltid1 = nil              --选择的第一个点
    nc.seltid2 = nil              --选择的第二个点
    nc.shipId = shipId or 1       --编队id
    nc.selegdata = nil            --选择的第一个点的宝石数据
    nc.planId = planId or 1       --方案id
    nc.lineArr = {}
    nc.pointArr = {}
    nc.activePointArr = {}
    nc.isMoveGem = false        --是否在转移宝石
    G_ap("public/acYlc/acYlc")  --重玩按钮
    G_ap("public/acFtyx/acFtyx1") --奖励预览
    return nc
end

--设置对话框里的tableView
function shipFormationPlanEditDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local propNode = shipFormationVoApi:showPropListNode(self.layerNum,self) 
    self.bgLayer:addChild(propNode,10)
    propNode:setPosition(ccp(10,G_SH - 130))
    self.propNode = propNode

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "move" then     --转移
                self.isMoveGem = true
                self.seltid1 = data.tid
                self.selegdata = data.gdata
                self:updateTransferGemNode(data.tid,1)
            elseif data.type == "change" then           --镶嵌或者卸下
                self:refreshOnePointAndLine(data.tid) 
                self:refreshNextState()
                if data.isXq == true then               --镶嵌特效
                    local node = self.pointArr[data.tid].node
                    G_addOneEff(node,getCenterPoint(node),7,"ship_fm_eff_gemg_",{isOne = true,childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,anchorCcp=ccp(0.5,0.5)})
                end
            elseif data.type == "useForamtion" then     --使用推荐阵型
                self:updateUI()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)

    local bkg = G_addSp_noPlist(self.bgLayer, "public/shipFormation/ship_fm_pbg.jpg", ccp(G_SW / 2,G_SH - 79), {anchorCcp=ccp(0.5,1)})
    self.pBg = G_addSp_noPlist(self.bgLayer, "public/shipFormation/shipFormationBigPic/ship_fm_p_image1_1.png", ccp(G_SW / 2,G_SH), {anchorCcp=ccp(0.5,1)})
    self:setCurPlanBg() 

    local tips = G_addWrapLb(self.bgLayer, ccp(319.76,G_SH - 160 - 30), getlocal("ship_formation_plan_tips",{3,12}), G_getLS(18,18),G_SW, {fColor = ccc3(249,169,98),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.planTips = tips

    self:initPlanContent()
    --重置方案
    local function changeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cur = shipFormationVoApi:getCurActivePointNum(self.shipId,self.planId,1)
        local cur2 = shipFormationVoApi:getCurActivePointNum(self.shipId,self.planId,2)
        if cur + cur2 <= 0 then
            G_showTipsDialog(getlocal("backstage38009"))
            do return end
        end
        local callback = function()
            local function resetfunc()
                self:updateUI()
            end
            shipFormationVoApi:shipFormationReset(self.shipId,self.planId,resetfunc)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("ship_formation_reset_tips",{}),nil,self.layerNum+10)
    end
    local btnChange = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-43,G_SH- 854), nil, "acYlc_refreshBtn.png", "acYlc_refreshBtn.png", changeFunc, {anchorCcp=ccp(0.5, 0.5)})
    self.btnChange = btnChange

      --拥有属性
    local function yysxFunc()
        -- shipFormationVoApi:showFMInfoDialog(self.layerNum + 1)
        -- shipFormationVoApi:showAttrBounSD(self.layerNum + 1)
        -- shipFormationVoApi:showFMBagDialog(self.layerNum + 1) --背包
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:showAttrSD(self.layerNum + 1)
    end
    local btnYysx = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-43,G_SH - 930), nil, "ship_fm_jc.png", "ship_fm_jc.png", yysxFunc, {anchorCcp=ccp(0.5, 0.5)})
    self.btnYysx = btnYysx


    --推荐方案
    local function tjfnFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:showTjSD()
    end
    local btnTjfn = G_addBtn(self.bgLayer, self.layerNum, ccp(51.5,G_SH- 915), nil, "ship_fm_tjfn.png", "ship_fm_tjfn.png", tjfnFunc, {anchorCcp=ccp(0.5, 0.5)})
    local t = G_addWrapLb(btnTjfn, ccp(G_getW(btnTjfn) / 2,G_getH(btnTjfn) / 2), getlocal("ship_formation_plan_tjfn"), G_getLS(18,16),120, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.btnTjfn = btnTjfn

    --下一步
    local function nextFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local state,num1,num2 = shipFormationVoApi:getPlanState(self.shipId,self.planId)
        if state == 3 then
            G_showTipsDialog(getlocal("ship_formation_next_state3",{num1,num2}))
            return 
        end
        self:clickNextFunc()
    end
    local btnNext = G_addSp(self.bgLayer,ccp(320,G_SH- 936),"newUI_btn5.png",{layerNum = self.layerNum,callFun = nextFunc,anchorCcp = ccp(0.5,0.5),tag = 2})
    local labelNext = G_addWrapLb(btnNext, getCenterPoint(btnNext),getlocal("ship_formation_next_state4"),22,156, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.btnNext = btnNext
    self.labelNext = labelNext

    local tipsNext = G_addWrapLb(self.bgLayer, ccp(320,140),getlocal("ship_formation_next_state4"),22,G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.tipsNext = tipsNext

    self:initPointAndLine()
    self:initTransferGemNode()
    self:updateUI()

    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==208)then
        otherGuideMgr:toNextStep()
    end
end

function shipFormationPlanEditDialog:updateUI()
    self.activePointArr = {}
    self:showLine()
    self:refreshAllPointAndLine()
    self:refreshNextState()
    self:setCurPlanBg()
end

function shipFormationPlanEditDialog:refreshNextState()
    local curPlanActive = shipFormationVoApi:planIsActive(self.shipId,self.planId)
    self.btnNext:setVisible(not curPlanActive)
    
    if curPlanActive then
        self.tipsNext:setVisible(true)
        self.tipsNext:setString(getlocal("ship_formation_active_tips"))
    else    --未激活
        local state,num1,num2 = shipFormationVoApi:getPlanState(self.shipId,self.planId)
        self.tipsNext:setString(getlocal("ship_formation_next_state" .. state,{num1,num2}))
        self.btnNext:setVisible(state == 4)
        self.tipsNext:setVisible(state ~= 4)
        --在激活其他方案时，最后一步宝石就出现激活方案按钮，点击后弹出提示告诉玩家需要分配军令才可以激活
        if state == 3 then
            self.btnNext:setVisible(true)
            self.tipsNext:setVisible(false)
        end
    end

     --历史激活的最大数量 当前激活的数量 最大可激活的数量
    self:setPlanTips()

     self.btnTjfn:setVisible(shipFormationVoApi:isShowTjPlan(self.shipId))
end

function shipFormationPlanEditDialog:setPlanTips()
    local max = shipFormationVoApi:getLsMaxActivePoint(self.shipId)
    local activateLimit = shipFormationVoApi:getCfg("activateLimit")
    local cur = shipFormationVoApi:getCurActivePointNum(self.shipId,self.planId,1)
    self.planTips:setVisible(cur < activateLimit)
    self.planTips:setString(getlocal("ship_formation_plan_tips",{cur,max}))

    if max < activateLimit and cur == max then
        self.planTips:setVisible(false)
    end
end

function shipFormationPlanEditDialog:initPlanContent()

    if self.plantContent and  G_isNull(self.plantContent) == false then
        self.plantContent:removeFromParentAndCleanup(true)
        self.plantContent = nil
    end

    self.plantContent = CCLayer:create()
    self.plantContent:setAnchorPoint(ccp(0,0))
    self.plantContent:setPosition(0, 0)
    self.bgLayer:addChild(self.plantContent)

    local nameList, idList ,noUnLockNum= shipFormationVoApi:getPlanList(self.shipId)
    local lvW = 322
    local function selectHandler(selectIdx)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if selectIdx > noUnLockNum then
            G_showTipsDialog(getlocal("ship_plan_unlock_tips",{noUnLockNum}))
            do return end
        end
        self:clickPlan(selectIdx)
    end
    local function notPopCallBack()        --不让弹出时候的回调
        local able ,cur,max = shipFormationVoApi:planCanActive(self.shipId)
        if not able then
            G_showTipsDialog(getlocal("ship_formation_plan_tips2",{max}))
            return false
        end
    end
    local listParams = {notPopCallBack = notPopCallBack,showProNum = 2, pos = {G_SW / 2 - lvW / 2,G_SH - 145 - 30}, parent = self.plantContent}
    listParams.picName = {"comboBox_blackBg.png", "ac_jjjg_dropDown.png", "ac_jjjg_dropDown.png"}
    self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, self.planId, idList, lvW, nil, nil, 1, listParams)
end

function shipFormationPlanEditDialog:initPointAndLine()

    if self.midLayer and  G_isNull(self.midLayer) == false then
        self.midLayer:removeFromParentAndCleanup(true)
        self.midLayer = nil
    end

    self.midLayer = CCLayer:create()
    self.midLayer:setAnchorPoint(ccp(0,0))
    self.midLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.midLayer)

    local tLineNums = shipFormationVoApi:getCfg("lineList") 
    if tLineNums and tLineNums[self.shipId] then
        for key, value in pairs(tLineNums[self.shipId]) do --multiCfg
            local pos = shipFMPlanPointCfg.lineCfg[key]
            self.lineArr[key] = {}
            local sp = G_addSp(self.midLayer,ccp(pos[1],G_SH - pos[2]),self:getLinePic(key,1),{layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
            self.lineArr[key].key = key
            self.lineArr[key].sp = sp
        end
    end

    local clickPoint = function(t1,t2,tag)
        local tid = "t" .. tag
        if self.isMoveGem then      --如果在转移宝石
            local state,cfg = shipFormationVoApi:checkPointState(self.shipId,self.planId,tid)
            if state ~= 2 then --没激活激活不能转移
                G_showTipsDialog(getlocal("ship_formation_move_tips1"))
            elseif not cfg.inlaySkill then
                G_showTipsDialog(getlocal("ship_formation_move_tips3"))
            else
                if self.seltid2 and self.seltid2 ~= tid then
                    self.pointArr[self.seltid2].sel1:setVisible(false)
                    self.pointArr[self.seltid2].sel2:setVisible(false)
                end
                self.seltid2 = tid
                self:updateTransferGemNode(tid)
            end
        else
            local node = self.pointArr[tid].node
            if node and node:isVisible() then
                self:clickPointFunc(tid)
            end 
        end
    end

    local tList = shipFormationVoApi:getCfg("tList") 
    for key, value in pairs(tList[self.shipId]) do
        local tag = string.match(key, "%d+")
        local pos = shipFMPlanPointCfg.ponitCfg[value.tid]
	    local node = G_addNode(self.midLayer,ccp(pos[1],G_SH - pos[2]),{childNum = 2,size = CCSizeMake(84, 84), anchorCcp = ccp(0.5,0.5)})
        local sp = G_addSp(node,getCenterPoint(node),"ship_fm_point2.png",{childNum = 2,tag = tonumber(tag),layerNum = self.layerNum,callFun = clickPoint,anchorCcp = ccp(0.5,0.5)})
        local textture = sp:getTexture()
        local texttname = textture:getName()
        local gem = G_addSp(node,getCenterPoint(node),"shipFormation_g1_sicon.png",{childNum = 2,tag = tonumber(tag),anchorCcp = ccp(0.5,0.5)})
        local sel1 = G_addSp(node,getCenterPoint(node),"ship_fm_select_1.png",{childNum = 2,tag = tonumber(tag),anchorCcp = ccp(0.5,0.5)})
        local sel2 = G_addSp(node,ccp(42,85),"ship_fm_sj_2.png",{childNum = 2,tag = tonumber(tag),anchorCcp = ccp(0.5,0.5)})
        gem:setVisible(false)sel1:setVisible(false)sel2:setVisible(false)
        self.pointArr[key] = {state = 1,node = node,key = value.tid,sp = sp,gem = gem,sel1 = sel1,sel2 = sel2}
    end
end

function shipFormationPlanEditDialog:refreshAllPointAndLine()
    --点在前 线在后 线的状态依赖点的状态
    for key, value in pairs(self.pointArr) do
        self:refreshOnePointAndLine(key)
    end

    for key, value in pairs(self.lineArr) do
        local state = shipFormationVoApi:checkLineState(self.shipId,self.planId,key)
        G_changeSprite(value.sp,self:getLinePic(key,state))
        self.lineArr[value.key].state = state       
        self.midLayer:reorderChild(value.sp,state == 2 and 1 or -1)
    end
    self:refreshBigPic()
end

function shipFormationPlanEditDialog:refreshOnePointAndLine(tid)
    --点在前 线在后 线的状态依赖点的状态
    local state,cfg,gemId = shipFormationVoApi:checkPointState(self.shipId,self.planId,tid)
    self:setPointImage(self.pointArr[tid].sp,cfg,state)
    self.pointArr[tid].state = state
    --宝石
    if state == 2 and gemId then --shipFormation_g1_sicon
        G_changeSprite(self.pointArr[tid].gem, self:getGemPic(gemId))
        self.pointArr[tid].gem:setVisible(true)
    else
        self.pointArr[tid].gem:setVisible(false)
    end

    if state == 2 then      --展示点位属性
        if G_table_contains(self.activePointArr, tid) == false then
            table.insert(self.activePointArr, tid)
        end
            --点亮的线
        if cfg.lines then
            for key, value in pairs(cfg.lines) do
                local state = shipFormationVoApi:checkLineState(self.shipId,self.planId,value)
                G_changeSprite(self.lineArr[value].sp,self:getLinePic(value,state))
                self.midLayer:reorderChild(self.lineArr[value].sp,state == 2 and 1 or -1)
            end
        end

        --变暗的线
        if cfg.mutexLine then
            local state = shipFormationVoApi:checkLineState(self.shipId,self.planId, cfg.mutexLine)
            G_changeSprite(self.lineArr[cfg.mutexLine].sp,self:getLinePic(cfg.mutexLine,state))
            self.midLayer:reorderChild(self.lineArr[cfg.mutexLine].sp,state == 2 and 1 or -1)
        end

        --互斥的点
        if cfg.mutexTid then
            local state = shipFormationVoApi:checkPointState(self.shipId,self.planId,cfg.mutexTid)
    
            self:setPointImage(self.pointArr[cfg.mutexTid].sp,shipFormationVoApi:getPointCfg(self.shipId,cfg.mutexTid),state)
            self.midLayer:reorderChild(self.pointArr[cfg.mutexTid].sp,state == 2 and 1 or -1)
        end

        --解锁的点
        if cfg.nextTid then
            for key, value in pairs(cfg.nextTid) do
                local state = shipFormationVoApi:checkPointState(self.shipId,self.planId,value)
                self:setPointImage(self.pointArr[value].sp,shipFormationVoApi:getPointCfg(self.shipId,value),state)
                self.midLayer:reorderChild(self.pointArr[value].sp,state == 2 and 1 or -1)
            end
        end

        if cfg.nutexTids then      --隐藏掉互斥的支援点
            for key, value in pairs(cfg.nutexTids) do
                self.pointArr[value].node:setVisible(state ~= 2)
                local tag = string.match(value, "%d+")
                --隐藏线
                local lineId = "l" .. tonumber(tag) .. "1" 
                if self.lineArr[lineId] then
                    self.lineArr[lineId].sp:setVisible(state ~= 2)
                end
            end
        end
    end
end

function shipFormationPlanEditDialog:refreshBigPic()
    local changeBgTid = shipFormationVoApi:getCfg("changeBgTid")[self.shipId]
	local img = "public/shipFormation/shipFormationBigPic/ship_fm_p_image" .. self.shipId .. "_1.png"
	if changeBgTid then
		for key, value in pairs(changeBgTid) do
			local active,cfg = shipFormationVoApi:checkPointState(self.shipId,self.planId,value)
			if active and active == 2 and cfg.changeBgPic then
				img = "public/shipFormation/shipFormationBigPic/ship_fm_p_image" .. self.shipId .."_" .. cfg.changeBgPic .. ".png"
                self:hideLine()
            end
		end
	end
    self:setCurPlanBg(img)
end


function shipFormationPlanEditDialog:hideLine()
    for key, value in pairs(self.lineArr) do
        if not shipFMPlanPointCfg.multiCfg[key] then
            value.sp:setVisible(value.state == 2)
        end
    end

    for key, value in pairs(self.pointArr) do
        local cfg = shipFormationVoApi:getPointCfg(self.shipId,key)
        if cfg.tType == 1 then
            value.node:setVisible(value.state == 2)
            value.sp:setVisible(value.state == 2)
        end
    end
end

function shipFormationPlanEditDialog:showLine()
    for key, value in pairs(self.lineArr) do
        value.sp:setVisible(true)
    end

    for key, value in pairs(self.pointArr) do
        value.node:setVisible(true)
        value.sp:setVisible(true)
    end
end


function shipFormationPlanEditDialog:getLinePic(lineId,state)
    local imgId = lineId
    if shipFMPlanPointCfg.multiCfg[lineId] then --复用的资源
        imgId = shipFMPlanPointCfg.multiCfg[lineId]
    end
    local str = "ship_fm_" .. imgId .. "_"  .. state ..  ".png"
    self.lineArr[lineId].state = state  
    return str
end


function shipFormationPlanEditDialog:getGemPic(gemId)
    local gdata = shipFormationVoApi:getGemData(gemId)
    local icon = "shipFormation_" .. gdata[1] .. "_sicon.png"
    return icon
end

function shipFormationPlanEditDialog:clickPointFunc(tid)
    -- local tid = "t" .. tag
    local state,cfg = shipFormationVoApi:checkPointState(self.shipId,self.planId,tid)
    if state == 0 then
        local doneBack = function (type)
            local max = shipFormationVoApi:getCurActivePointNum(self.shipId,self.planId,1)
            if type == 1 then --主战点
                if max >= 12 then
                    G_showTipsDialog(getlocal("shipformation_max_point"))
                else
                    G_showTipsDialog(getlocal("ship_formation_lock_tips"))
                end
            elseif type == 2 then --支援点
                if max < 12 then
                    G_showTipsDialog(getlocal("ship_formation_plan_tips2",{12}))
                else
                    G_showTipsDialog(getlocal("ship_formation_lock_tips"))
                end
            end
        end
        self:showPointSD(tid,doneBack)
        return 
    elseif state == 1 then
        local doneBack = function ()
            local callback = function ()
                G_showTipsDialog(getlocal("ship_formation_unlock_tips"))
                self:refreshOnePointAndLine(tid)
                self:refreshNextState()
                self:showActivePointEff(tid)
                if cfg.changeBgPic then --切换背景
                    self:refreshBigPic()
                end
            end
            shipFormationVoApi:optActivate(self.shipId,self.planId,tid,callback)
        end
        self:showPointSD(tid,doneBack)
    elseif state == 2 then      --已经激活镶嵌宝石
        local doneBack = function ()
            self:showGemSD(tid)
        end
        self:showPointSD(tid,doneBack)
    end
end

--激活点的特效
function shipFormationPlanEditDialog:showActivePointEff(tid)
    local able = false
    local estr = "ship_fm_eff_pt_"  
    local zstr = "ship_fm_eff_lg_"      --支援点特效
    local zPos = ccp(100,G_SH - 726)
    local node = self.pointArr[tid].node
    local cfg = shipFormationVoApi:getPointCfg(self.shipId,tid)
    if cfg.isEnd and cfg.nextTid then --终点激活了就可以激活支援点了
        able = true
        estr = "ship_fm_eff_hx_"
        -- if cfg.nutexTids then      --隐藏掉互斥的支援点
        --     for key, value in pairs(cfg.nutexTids) do
        --         self.pointArr[value].node:setVisible(false)
        --         local tag = string.match(value, "%d+")
        --         --隐藏线
        --         local lineId = "l" .. tonumber(tag) .. "1" 
        --         if self.lineArr[lineId] then
        --             self.lineArr[lineId].sp:setVisible(false)
        --         end
        --     end
        -- end
        --支援点特效
        local zNode = self.pointArr[cfg.nextTid[1]].node
        local x = zNode:getPositionX() or 0
        if x > (G_SW / 2) then
            zstr = "ship_fm_eff_rg_"
            zPos = ccp(487,G_SH - 255)
        end
    end
    local effBack = function ()
        if able then
            G_addOneEff(self.bgLayer,zPos,10,zstr,{scale = 1,isOne = true,childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,anchorCcp=ccp(0.5,0.5)})
        end
    end
    local scale = able and 2 or 1
    G_addOneEff(node,getCenterPoint(node),10,estr,{scale = scale,delayTime2 = 0.3,callBack = effBack,isOne = true,childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,anchorCcp=ccp(0.5,0.5)})
end

function shipFormationPlanEditDialog:setCurPlanBg()
    local img = shipFormationVoApi:getPlanBgPic(self.shipId,self.planId)
    if self.pBg then
        self.pBg:initWithFileName(img)
        self.pBg:setAnchorPoint(ccp(0.5,1))
        self.pBg:setPosition(ccp(G_SW / 2,G_SH))
    end
end

function shipFormationPlanEditDialog:setPointImage(sp,cfg,state)
    local str = "ship_fm_point" .. state ..".png"
    if (cfg.isStart or cfg.changeBgPic) then      --开始结束点 特殊图
        local id = 1
        if cfg.changeBgPic then
            id = 2
        end
        str = "ship_fm_point" .. state .."_" .. id .. ".png"
    end
    local active , gemId= shipFormationVoApi:checkPointActive(self.shipId,self.planId,cfg.tid)
    if gemId then
        str = "ship_fm_point_gem.png"
    end
    G_changeSprite(sp,str)
end

function shipFormationPlanEditDialog:clickPlan(selectIdx)
    local state = shipFormationVoApi:planIsUnlock(self.shipId,selectIdx)
    if not state then
        self:buyPlan(selectIdx)
    else
        if selectIdx ~= self.planId then --切换方案
            self.planId = selectIdx 
            self:updateUI()
        end
    end
end

function shipFormationPlanEditDialog:buyPlan(selectIdx)
    local gemCostNum = shipFormationVoApi:getCfg("planCost")[selectIdx]
    local function confirm()
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    shipFormationVoApi:initData(sData.data)
                end
                self:initPlanContent()
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                playerVoApi:setGems(playerVoApi:getGems() - gemCostNum)
            end
        end
        socketHelper:shipFormation_buyplan(self.shipId,requestCallBack)
    end
    if gemCostNum > playerVoApi:getGems() then
        GemsNotEnoughDialog(nil, nil, gemCostNum - playerVoApi:getGems(), self.layerNum + 2, gemCostNum)
    else
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("armyUniform_buyPrompt", {gemCostNum, selectIdx}), nil, self.layerNum + 1,nil,nil,cancleCallBack)
    end
end

function shipFormationPlanEditDialog:showPointSD(pointId,callback)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationPointSD"
    local td = shipFormationPointSD:new()
    local initData = {
        layerNum = self.layerNum + 1,
        titleStr = getlocal("ship_formation_point_title_" .. pointId),
        shipId = self.shipId,
        planId = self.planId,
        pointId = pointId,
        noTouch = true,
        needRefresh = true,
        dataTb = {
            okBack = callback,
        }
    }
    td:init(initData)
end

function shipFormationPlanEditDialog:showGemSD(pointId)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationGemSD"
    local td = shipFormationGemSD:new()
    local initData = {
        layerNum = self.layerNum + 1,
        titleStr = getlocal("ship_formation_change_gem"),
        shipId = self.shipId,
        planId = self.planId,
        pointId = pointId,
        needRefresh = true,
        noTouch = true,
        dataTb = {}
    }
    td:init(initData)
end

function shipFormationPlanEditDialog:showAttrSD(layerNum)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationAttrSD"
    local td = shipFormationAttrSD:new()
    local initData = {
        layerNum = layerNum,
        shipId = self.shipId,
        planId = self.planId,
        pointId = pointId,
        titleStr = getlocal("battlebuff_overview"),
        noTouch = true,
        dataTb = self.activePointArr
    }
    td:init(initData)
end

function shipFormationPlanEditDialog:showTjSD()
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationTjSD"
    local td = shipFormationTjSD:new()
    local initData = {
        layerNum = self.layerNum + 1,
        titleStr = getlocal("ship_formation_plan_tjfn"),
        shipId = self.shipId,
        planId = self.planId,
        pointId = nil,
        noTouch = true,
        dataTb = {}
    }
    td:init(initData)
end

function shipFormationPlanEditDialog:clickNextFunc()
    local curPlanActive = shipFormationVoApi:planIsActive(self.shipId,self.planId)
    local state = shipFormationVoApi:getPlanState(self.shipId,self.planId)
    if state == 4 and not curPlanActive then
        local function socketCallback(fn, data)
            self:refreshNextState()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
        end
        shipFormationVoApi:shipFormationActivPlan(self.shipId,self.planId,socketCallback)
    end
end

--转移宝石节点
function shipFormationPlanEditDialog:initTransferGemNode()
    if self.transferNode and  G_isNull(self.transferNode) == false then
        self.transferNode:removeFromParentAndCleanup(true)
        self.transferNode = nil
    end

    self.transferNode = CCLayer:create()
    self.transferNode:setAnchorPoint(ccp(0,0))
    self.transferNode:setPosition(0, 0)
    self.bgLayer:addChild(self.transferNode,2)


    local contentbg = G_addSp(self.transferNode,ccp(G_SW / 2,144),"ship_fm_bszy_f.png",{anchorCcp = ccp(0.5,0)})
    local arrow = G_addSp(contentbg,ccp(G_getW(contentbg) /2 + 2,172),"newUI_arrow2.png",{scale = 0.8,anchorCcp = ccp(0.5,0.5)})
    
    self.leftNode = G_addSp(contentbg,ccp(155,170),"ship_fm_csbs_f.png",{anchorCcp=ccp(0.5,0.5)})
    self.rightNode = G_addSp(contentbg,ccp(487,170),"ship_fm_zybs_f.png",{anchorCcp=ccp(0.5,0.5)})
    -- local ltitle = G_addWrapLb(self.leftNode,ccp(10,G_getH(self.leftNode) - 18),"",G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    -- local ltext = G_addWrapLb(self.leftNode,ccp(G_getPx(ltitle),G_getPy(ltitle) - 18),"",G_getLS(16,16),200, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
    
     -- 描述
    --  local lbColor = ccc3(0,0,0)
 

    -- local rtitle = G_addWrapLb(self.rightNode,ccp(G_getPx(ltitle),G_getH(self.rightNode) - 24),"",G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    -- local rtext = G_addWrapLb(self.rightNode,ccp(G_getPx(rtitle),G_getPy(rtitle) - 18),"",G_getLS(16,16),200, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
    
    -- self.ltitle = ltitle
    -- self.ltext = ltext
    -- self.rtitle = rtitle
    -- self.rtext = rtext

    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.seltid1 and self.seltid2 then
            local function socketCallback(fn, data)
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                self:refreshOnePointAndLine(self.seltid1) 
                self:refreshOnePointAndLine(self.seltid2)
                self:closeTransferGemNode()
            end
            shipFormationVoApi:shipFormationReplace(self.shipId,self.planId,self.seltid1,self.seltid2,socketCallback)
        else
            G_showTipsDialog(getlocal("ship_formation_move_tips2"))
        end
    end
    --转移按钮
    local btn3 = G_addBtn(contentbg,self.layerNum,ccp(G_SW / 2,37),getlocal("armorMatrix_change"),"newUI_btn5.png","newUI_btn5.png",clickBtn,{anchorCcp = ccp(0.5,0)})


     --退出转移
    local function exitFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:closeTransferGemNode()
    end
    local retrun = G_addSp(contentbg,ccp(G_SW - 40,37),"ship_fm_return.png",{layerNum = self.layerNum,callFun = exitFunc,anchorCcp = ccp(0.5,0),tag = 2})
    self.transferNode:setVisible(false)
    self.transferNode:setPositionX(999)
end

function shipFormationPlanEditDialog:closeTransferGemNode()
    self:setPlanTips()
    self.isMoveGem = false
    self.pointArr[self.seltid1].sel1:setVisible(false)
    self.pointArr[self.seltid1].sel2:setVisible(false)
    if self.seltid2 then
        self.pointArr[self.seltid2].sel1:setVisible(false)
        self.pointArr[self.seltid2].sel2:setVisible(false)
    end
    self.seltid1 = nil
    self.seltid2 = nil
    self.selegdata = nil
    self.transferNode:setVisible(false)
    self.transferNode:setPositionX(999)
    self.propNode:setVisible(true)
    self.propNode:setPositionX(10)
    self.midLayer:setPositionY(0)
    self.comboBoxBtn.bgLayer:setVisible(true)
    self.comboBoxBtn.bgLayer:setPositionX(G_SW / 2 - 322 / 2)
end

function shipFormationPlanEditDialog:openTransferGemNode()
    self.transferNode:setVisible(true)
    self.transferNode:setPositionX(0)
    self.midLayer:setPositionY(115)
    self.comboBoxBtn.bgLayer:setVisible(false)
    self.comboBoxBtn.bgLayer:setPositionX(999)
    self.propNode:setVisible(false)
    self.propNode:setPositionX(999)

    if self.planTips:isVisible() then
        self.planTips:setVisible(false)
    end
end
--刷新宝石界面数据
function shipFormationPlanEditDialog:updateTransferGemNode(tid,type)
    self:openTransferGemNode()
    local img1 = "ship_fm_select_1.png"
    local img2 = "ship_fm_sj_1.png"
    local rgRate = self.selegdata and self.selegdata[2] or nil
    local str1,color1 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,tid,2,rgRate)

    if type == 1 then   --选择的第一个点
        if self.leftNode then
            self.leftNode:removeAllChildrenWithCleanup(true)
        end
        local ltitle = G_addWrapLb(self.leftNode,ccp(10,G_getH(self.leftNode) - 18),getlocal("ship_formation_point_title_" .. tid),G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
        local ltext = G_addLabelView(self.leftNode, self.layerNum, ccp(G_getPx(ltitle),5), CCSizeMake(200, 60), str1, {anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=color1, childNum=3, lbType="left"})
    else
        if self.rightNode then
            self.rightNode:removeAllChildrenWithCleanup(true)
        end
        img1 = "ship_fm_select_2.png"
        img2 = "ship_fm_sj_2.png"
        local rtitle = G_addWrapLb(self.rightNode,ccp(10,G_getH(self.rightNode) - 18),getlocal("ship_formation_point_title_" .. tid),G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
        local rtext = G_addLabelView(self.rightNode, self.layerNum, ccp(G_getPx(rtitle),5), CCSizeMake(200, 60), str1, {anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=ccc3(213,213,213), childNum=3, lbType="left"})
    end
    self.pointArr[tid].sel1:setVisible(true)
    self.pointArr[tid].sel2:setVisible(true)
    G_changeSprite(self.pointArr[tid].sel1,img1)
    G_changeSprite(self.pointArr[tid].sel2,img2)
end

function shipFormationPlanEditDialog:doSendOnClose()
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==212)then
        eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "closePlan"})
        otherGuideMgr:toNextStep(213)
    end
end


function shipFormationPlanEditDialog:dispose()
    G_rp("public/acYlc/acYlc") --重玩按钮
    G_rp("public/acFtyx/acFtyx1") --奖励预览
    local img = shipFormationVoApi:getPlanBgPic(self.shipId,self.planId)
    if img then
        G_rj(img)
    end
    G_rj("public/shipFormation/ship_fm_pbg.jpg")
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
    if self.propNode then
        self.propNode.ctrl:dispose()
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




