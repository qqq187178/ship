
acJdgfDialog=commonDialog:new()

function acJdgfDialog:new(layerNum,openType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.openType = openType  
    self.planId = 1
    self.mapNodeArr = {}
    --新增
    G_ap("public/acJdgf/acJdgfImage")
    --团结礼包按钮和特效
    -- G_ap("public/acXrzz/acXrzz")
    -- G_ap("public/acXzzz/acXzzzEff")
     --下拉框
     G_ap("public/acJjjg/acJjjgImages")
    return nc
end

function acJdgfDialog:loadingData()
    acJdgfVoApi:requestInit(function()
        self:initTableView()
    end)
   
end

function acJdgfDialog:initTableView()
    self.planId = acJdgfVoApi:checkLevelType()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo =  acJdgfVoApi:getAcVo()
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 94))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 23))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel

    local timeTips2=GetTTFLabel(getlocal("recRewardTime") .. " :",G_getLS(20,16))
    timeTips2:setColor(ccc3(101,227,254))
    timeTips2:setAnchorPoint(ccp(0.5,0.5))
    timeTips2:setPosition(ccp(G_SW / 2,G_getPy(timeLabel) - 23))
    self.bgLayer:addChild(timeTips2,4)

    local timeStr2=activityVoApi:getActivityTimeStr(self.vo.et - 86400,self.vo.et)
    local timeLabel2=GetTTFLabel(timeStr2,G_getLS(20,16))
    timeLabel2:setAnchorPoint(ccp(0.5,0.5))
    timeLabel2:setPosition(ccp(G_SW / 2,G_getPy(timeTips2) - 23))
    self.bgLayer:addChild(timeLabel2,4)


    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acJdgf/ac_jdgf_main_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    --战令
    local function zlFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        -- G_dadian2("ac_jdgf_zl_click_num", 1)
        PlayEffect(audioCfg.mouseClick)
        acJdgfVoApi:showPlanEditDialog(self.layerNum + 1)
    end
    local zlBtn = G_addBtn(self.bkg,self.layerNum, ccp(2,G_getH(self.bkg) - 70),"","ac_jdgf_btn_zl.png","ac_jdgf_btn_zl.png",zlFunc,{anchorCcp=ccp(0,1),childNum = 2})
    local zlLb = G_addWrapLb(zlBtn,ccp(G_getCx(zlBtn),4),getlocal("ac_jdgf_btn_zl"),G_getLS(18,16),100,{anchorCcp=ccp(0.5,1),lbType="center",lbVType="top",fColor=ccc3(255,255,255)})
    
    --成就
    local function cjFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        -- G_dadian2("ac_jdgf_cj_click_num", 1)
        PlayEffect(audioCfg.mouseClick)
        acJdgfVoApi:showCjSD(self.layerNum)
    end
    local cjBtn = G_addBtn(self.bkg,self.layerNum, ccp(G_SW - 2,G_getH(self.bkg) - 70),"","ac_jdgf_btn_tzcj.png","ac_jdgf_btn_tzcj.png",cjFunc,{anchorCcp=ccp(1,1),childNum = 2})
    local cjLb = G_addWrapLb(cjBtn,ccp(G_getCx(cjBtn),4),getlocal("ac_jdgf_btn_cj"),G_getLS(18,16),100,{anchorCcp=ccp(0.5,1),lbType="center",lbVType="top",fColor=ccc3(255,255,255)})
    

    -- if base.tjlb == 1 then -- 团结礼包开关没开
    --     local function jumpFunc()
    --         if G_checkClickEnable()==false then
    --             do return end
    --         else
    --             base.setWaitTime=G_getCurDeviceMillTime()
    --         end
    --         PlayEffect(audioCfg.mouseClick)
    
    --          if tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit then
    --             if (playerVoApi:getPlayerLevel() < tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit) then
    --                 G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit}))
    --                 do return end
    --             end
    --         end
    --         G_closeAllCommonDialog()
    --         mainUiQuickBtn:showDailyHappy("tjlb")
    --     end
    --     local btn_tjlb = G_addBtn(self.bkg, self.layerNum, ccp(G_SW - 1,256), "", "ac_xrzz_iconTjlb.png", "ac_xrzz_iconTjlb.png", jumpFunc, {anchorCcp=ccp(1,0)})
    --     local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
    --     G_addWrapLb(btn_tjlb, ccp(G_getW(btn_tjlb)/2, 0), getlocal("activity_tjlb_title"), G_getLS(20, 18), 160,{anchorCcp = ccp(0.5, 1),childNum=3,lbType = "center"})
    -- end
    
    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "refresh" then     --刷新地图
                self:updateUI()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("jdgf.message",self.dialogListener)

    self:initMapList()
    self:initPlanContent()

    local tb = {anchorCcp = ccp(1, 1)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 13, G_SH-88), 6, "ac_jdgf_info_",tb)



    -- local function nextLevelFunc()
    --      -- --测试接口 获得道具
    --     acJdgfVoApi:requestTest(function()
            
    --     end)
    -- end
    -- self.nextBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2, 100),"获得道具", 
    --                          "newUI_btn5.png", "newUI_btn5.png", nextLevelFunc, {anchorCcp=ccp(0.5,0)})
end

function acJdgfDialog:initMapList()
    self.mapList = acJdgfVoApi:getMapList()
    local mapBack = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acJdgfVoApi:isRewardTime(true) then
            do return end
        end
        local id = self.mapList[tag].id
        local state = acJdgfVoApi:getLevelState(id)
        if state == 0 then
            G_showTipsDialog(getlocal("ac_jdgf_td_tips",{tag - 1}))
            do return end
        end
        acJdgfVoApi:showMapSD(self.layerNum,{mapIndex = id})
    end

    local posArr = {
        ccp(103,618),ccp(284,547),ccp(463,547),ccp(184,447),ccp(341,417),
        ccp(140,333),ccp(412,321),ccp(76,198),ccp(328,205),ccp(400,133),
    }
    for k, v in pairs(self.mapList) do
        local pos = posArr[k]
        local state = acJdgfVoApi:getLevelState(v.id)
        local icon = G_addSp(self.bkg,ccp(pos.x,G_getH(self.bkg) - pos.y),"ac_jdgf_gk_state1.png",{tag = k,layerNum = self.layerNum,callFun = mapBack,anchorCcp=ccp(0,1)})
        local elb = G_addLb(icon,ccp(96,G_getH(icon) - 33),getlocal("xxl_fight_title",{v.id}),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5)})
        self.mapNodeArr[k] = {lv = elb,icon = icon}
    end
    self:refreshMapNode()
end

function acJdgfDialog:initPlanContent()
    if self.plantContent and  G_isNull(self.plantContent) == false then
        self.plantContent:removeFromParentAndCleanup(true)
        self.plantContent = nil
    end
    local sign = acJdgfVoApi:getJdgfLevelType()  --如果保存过本地 说明选择过了 要显示难度
    if sign then
    else
        local type = acJdgfVoApi:checkLevelType()
        if type == 1 then   --简单模式不显示方案      还没解锁困难模式 不显示难度
            return 
        end
    end

    self.plantContent = CCLayer:create()
    self.plantContent:setAnchorPoint(ccp(0,0))
    self.plantContent:setPosition(0, 0)
    self.bgLayer:addChild(self.plantContent)

    local nameList, idList ,noUnLockNum= acJdgfVoApi:getPlanList()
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
        -- local able ,cur,max = shipFormationVoApi:planCanActive(self.shipId)
        -- if not able then
        --     G_showTipsDialog(getlocal("ship_formation_plan_tips2",{max}))
        --     return false
        -- end
    end
    local listParams = {notPopCallBack = notPopCallBack,showProNum = 2, pos = {G_SW / 2 - lvW / 2,199}, parent = self.plantContent}
    listParams.picName = {"comboBox_blackBg.png", "ac_jjjg_dropUp.png", "ac_jjjg_dropUp.png"}
    self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, self.planId, idList, lvW, nil, nil, 2, listParams)
end

function acJdgfDialog:clickPlan(selectIdx)
    if selectIdx ~= self.planId then --切换方案
        self.planId = selectIdx 
        acJdgfVoApi:setJdgfLevelType(selectIdx)
        acJdgfMapItem.AI_DIFFICULTY_DEFAULT = acJdgfVoApi:checkLevelType()
        self:updateUI()
    end
end

function acJdgfDialog:updateUI()
    self.mapList = acJdgfVoApi:getMapList()
    self:refreshMapNode()
end

function acJdgfDialog:refreshMapNode()
    for k, v in pairs(self.mapNodeArr) do
        if v and v.icon then
            local data = self.mapList[k]
            G_changeSprite(v.icon, "ac_jdgf_gk_state" .. acJdgfVoApi:getLevelState(data.id) + 1 .. ".png")
            v.lv:setString(getlocal("xxl_fight_title",{data.id}))
        end
    end
end

function acJdgfDialog:dispose()
    G_rj("public/acJdgf/ac_jdgf_main_bg.jpg")
    G_rp("public/acJdgf/acJdgfImage")
    -- G_rp("public/acXrzz/acXrzz")
    -- G_rp("public/acXzzz/acXzzzEff")
    G_rp("public/acJjjg/acJjjgImages")
 
    self.mapNodeArr= nil
    if self.dialogListener then
        eventDispatcher:removeEventListener("jdgf.message",self.dialogListener)
        self.dialogListener = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




