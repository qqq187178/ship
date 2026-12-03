acRcxl2Dialog=commonDialog:new()

function acRcxl2Dialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acRcxl2Dialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.rcxl2 then
            acRcxl2VoApi:updateData(sData.data.rcxl2) 
            self:initTitle()
        end
    end
    socketHelper:rcxl2_refresh(realSwitchSubTab)
end

function acRcxl2Dialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.myTime = base.serverTime
    self.refreshCount = 0

    local vo=acRcxl2VoApi:getAcVo()

    self.taskState = 1 --1 未完成 2 已完成未领取 3 已完成已领取

    local taskGroup = vo.group
    
    self.taskList = vo.acCfg.taskList[taskGroup]

    -- info  活动Banner 时间和弹出信息
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.rcxl2Banner =CCSprite:create("public/acRcxl/acRcxl2_Banner1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.rcxl2Banner:setAnchorPoint(ccp(1,1))
    self.rcxl2Banner:setPosition(G_SW,G_SH-80)
    self.rcxl2Banner:setScale(G_SW/self.rcxl2Banner:getContentSize().width)
    self.bgLayer:addChild(self.rcxl2Banner)

    local timeLb1,timeLb2 =G_addAcTime(self.rcxl2Banner, vo.st, vo.acEt, ccp(G_SW/2, G_getH(self.rcxl2Banner) - 10), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(self.rcxl2Banner, self.layerNum+1, ccp(G_SW - 35, G_getH(self.rcxl2Banner)-30), 3, "ac_rcxl1_info",{touchNum=5, scale=1})
    local positionLb = G_addLb(self.rcxl2Banner, ccp(G_SW/2, -5), getlocal("ac_hdlz_lb3"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
    positionLb:setColor(G_subTabTitleColorSelected)
    if vo.acCfg.isReset == 0 then
        positionLb:setVisible(false)
    end

    --屏蔽层
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg:setContentSize(CCSizeMake(G_SW,G_getH(self.rcxl2Banner)+110))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(1,1))
    topForbidBg:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg,6)

    --tv
    local tvY = 5
    local addH = 0
    if vo.acCfg.isReset == 0 then
        addH = G_getH(positionLb)
    end
    local tvH = G_SH - 80 - G_getH(self.rcxl2Banner) - 5 - G_getH(positionLb) - 5 - tvY + addH
    local len=#self.taskList
    local cellH=165
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellH, len)
end

function acRcxl2Dialog:tvHandler(cell,idx,cellH)
    --按钮 BtnCancleSmall.png BtnCancleSmall_Down.png 背景 ac_common_infoBkg2.png 任务描述文字背景 ac_common_titleBkg2.png
    local vo = acRcxl2VoApi:getAcVo()

    local voChanged = false
    --bkg
    local taskBkg = G_addScale9Sp(cell, ccp(G_SW/2,cellH/2), "acRcxl_cellBkg4.png", CCRect(50,40,1,1), CCSizeMake(G_SW-20,cellH-10), {anchorCcp=ccp(0.5,0.5)})

    --任务文本
    local taskStrBkg = G_addSp(taskBkg, ccp(5,G_getH(taskBkg)-5), "acRcxl_titleBkg.png", {anchorCcp=ccp(0,1)})
    local params = {}
    local nNum = vo.task[idx+1][1]
    local tNum = self.taskList[idx+1].value1
    if nNum > tNum then
        nNum = tNum
    end
    if self.taskList[idx+1].type == "jh" or self.taskList[idx+1].type == "jy" then
        params = {FormatNumber(nNum),FormatNumber(self.taskList[idx+1].value1)}
    elseif self.taskList[idx+1].type == "cj3" then
        local p2
        if self.taskList[idx+1].value2 == "r1" then
            p2 = getlocal("award_1")
        elseif self.taskList[idx+1].value2 == "r2" then
            p2 = getlocal("award_2")
        elseif self.taskList[idx+1].value2 == "r3" then
            p2 = getlocal("award_3")
        elseif self.taskList[idx+1].value2 == "r4" then
            p2 = getlocal("award_4")
        elseif self.taskList[idx+1].value2 == "gold" then
            p2 = getlocal("award_5")
        end
        params = {FormatNumber(self.taskList[idx+1].value1),p2,FormatNumber(nNum)}
    elseif self.taskList[idx+1].type == "cj2" then
        self.taskList[idx+1].type = "cj3"
        voChanged = true
        params = {FormatNumber(self.taskList[idx+1].value1),getlocal("adjutant_colorLv_0"),FormatNumber(nNum)}
    end
    local taskStr = G_getTaskName(self.taskList[idx+1].type,params)
    G_addLb(taskStrBkg, ccp(15, G_getH(taskStrBkg)/2), taskStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    if voChanged then
        self.taskList[idx+1].type = "cj2"
        voChanged = false
    end

    --任务奖励
    local rcxlRewardTb = FormatItem(self.taskList[idx+1].r,nil,true)
    local itemW = 80
    for k, v in pairs(rcxlRewardTb) do
        local rewardItem = G_addItem(cell, self.layerNum, ccp(30 + (k - 1)*(itemW + 15),20), itemW, v, {anchorCcp=ccp(0,0), touchNum=1, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,rewardItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-1)--宝箱
        end
    end

    --debugBtn
    local function debug()
        self.taskState = self.taskState + 1
        if self.taskState == 4 then
            self.taskState = 1
        end
        self:updateUI()
    end
    --G_addBtn(cell, self.layerNum, ccp(G_SW-250,10), "debug", "ac_common_btn13.png", "ac_common_btn14.png", debug, {anchorCcp=ccp(1,0), touchNum=1}) 
    ----

    --任务按钮函数
    local function state1()
        G_goToDialog(self.taskList[idx+1].type, self.layerNum, true)
    end

    local function state2()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.rcxl2 then
                acRcxl2VoApi:updateData(sData.data.rcxl2) 
                FormatItem2(sData.data.rcxl2.reward, true, true)
                self:updateUI()
                G_dadian2("ac_rcxl2_task_"..(idx+1),1)
            end
        end
        socketHelper:rcxl2_reward(idx+1,realSwitchSubTab)
    end

    --任务按钮
    if vo.task[idx+1][2] >= self.taskList[idx+1].limit then
        self.taskState = 3
    elseif nNum < tNum then
        self.taskState = 1
    else
        self.taskState = 2
    end
    local btnStr = "error"
    local enabledBtn = true
    local btnFunc = state1
    local btnPic = "BtnRechargeSmall.png"
    local btnPicDown = "BtnRechargeSmall_Down.png"
    if self.taskState == 1 then
        btnStr = getlocal("activity_heartOfIron_goto")
        enabledBtn = true
        btnFunc = state1
        btnPic = "BtnCancleSmall.png"
        btnPicDown = "BtnCancleSmall_Down.png"
    elseif self.taskState == 2 then
        btnStr = getlocal("daily_scene_get")
        enabledBtn = true
        btnFunc = state2
        btnPic = "BtnRechargeSmall.png"
        btnPicDown = "BtnRechargeSmall_Down.png"
    elseif self.taskState == 3 then
        btnStr = getlocal("activity_jinjiezhuangbei_2")
        enabledBtn = false
        btnPic = "BtnRechargeSmall.png"
        btnPicDown = "BtnRechargeSmall.png"
    end
    G_addBtn(cell, self.layerNum, ccp(G_SW-30,20), btnStr, btnPic, btnPicDown, btnFunc, {anchorCcp=ccp(1,0), touchNum=1, enabled=enabledBtn}) 

end

function acRcxl2Dialog:tick()
    if self.myTime~= nil and G_isToday(self.myTime) == false then
        if self.refreshCount < 10 then
            self:updateUI()
            self.refreshCount = self.refreshCount + 1
        end
    end
end

function acRcxl2Dialog:updateUI()
    local vo = acRcxl2VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acRcxl2Dialog:checkCanRefresh() == true then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
          end
        end
    end
end

function acRcxl2Dialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.myTime = nil
    self = nil

    spriteController:removeTexture("public/acRcxl/acRcxl2_Banner1.jpg")
end
