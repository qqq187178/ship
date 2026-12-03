-- 抵抗叛军（军团任务列表弹板）
defenceEnemyAllianceTaskSD=smallDialog:new()

function defenceEnemyAllianceTaskSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.allTasks = {}

    return nc
end

function defenceEnemyAllianceTaskSD:init(bgSrc, size, layerNum, titleStr, callBackFunc)
    
    self.layerNum = layerNum

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if callBackFunc then
            callBackFunc()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 标题
    local tfs = G_getLS(24,20)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    titleLb:setColor(G_ColorYellowPro)
    dialogBg:addChild(titleLb,1)

    -- 描述
    self.needScore = defenceEnemyVoApi:getAllianceTaskRewardRequireScore()
    local descLb = G_addWrapLb(self.bgLayer, ccp(self.bgSize.width/2, 5), getlocal("rebelReactor_lb92", {self.needScore}), G_getLS(20,16), self.bgSize.width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- tv背景
    local tvY = descLb:getPositionY() + G_getH(descLb) + 5
    self.tvWidth = self.bgSize.width - 10
    self.tvHeight = self.bgSize.height - 50 - tvY - 10
    self.cellH = 150
    local function nilFunc()
    end
    local tvBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 4, self.tvHeight + 10), {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=1, callFun=nilFunc, childNum=1})
    tvBg:setOpacity(180)
    self.tvBg = tvBg

    -- tv
    self:refreshTaskList()
    self:initTv()

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function defenceEnemyAllianceTaskSD:initTv()
    self.tvLen=#self.allTasks
    
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp((self.bgSize.width - self.tvWidth)/2, self.tvBg:getPositionY() + 5), self.layerNum, CCSizeMake(self.tvWidth, self.tvHeight), callFun, callFun2, self.cellH, self.tvLen)
end

function defenceEnemyAllianceTaskSD:tvHandler(cell,idx,cellH)
    local cellIndex = idx + 1
    local totalJoinNum = defenceEnemyVoApi:getTotalFightPersonNum() -- 抵抗叛军参与人数
    -- {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex, taskAwardState=taskAwardState}
    local cellData = self.allTasks[cellIndex]
    local taskCfg = cellData.cfg
    local taskSData = cellData.info
    local taskState = cellData.taskAwardState
    local originIndex = cellData.originIndex
    local maxSchedual = (taskCfg.type == "de2") and tonumber(taskCfg.value[2]) or tonumber(taskCfg.value[1])
    local taskSchedual
    local hasGotNum -- 奖励已领取份数
    local getLimitNum = defenceEnemyVoApi:getMaxGetNums() -- 奖励可领取最大份数
    local fontSize = G_getLS(20, 16)

    -- 背景
    local backSprite = G_addScale9Sp(cell, ccp(self.tvWidth/2, 5), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvWidth, self.cellH - 10), {anchorCcp=ccp(0.5, 0), childNum = 1})
    local bgH = G_getH(backSprite)
    -- 任务名字
    local titleBgStr = "ladder_shop_name_bg.png"
    local titleBg = G_addSp(backSprite, ccp(0, bgH), titleBgStr, {anchorCcp=ccp(0,1)})
    local taskName = ""
    if taskCfg.type == "de2" then
        taskSchedual = math.min(taskSData[1], maxSchedual) -- 任务进度
        taskName = getlocal("rebelReactor_taskName_"..taskCfg.type, {taskCfg.value[1], taskSchedual, maxSchedual})
        hasGotNum = taskSData[2]

    else
        taskSchedual = math.min(totalJoinNum, maxSchedual) -- 任务进度
        taskName = getlocal("rebelReactor_taskName_"..taskCfg.type, {taskSchedual, maxSchedual})
        hasGotNum = taskSData

    end
    local taskNameLb = G_addWrapLb(titleBg, ccp(10, G_getH(titleBg)/2), taskName, G_getLS(20,16), G_getW(titleBg) - 20, {anchorCcp=ccp(0, 0.5)})

    -- 奖励内容
    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    local award = FormatItem(taskCfg.r, nil, true)
    local iconPosY = 60
    local iconWidth = 70
    for j = 1, #award do
        local iconX = 10 + (j - 1) * (iconWidth + 10) + iconWidth/2
        local icon, iconScale = G_getItemIcon(award[j], iconWidth, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(iconX, iconPosY))
        backSprite:addChild(icon, 1)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum+1,88,0)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20)
        numLabel:setAnchorPoint(ccp(0.5, 0))
        numLabel:setPosition(iconX, 5)
        backSprite:addChild(numLabel, 2)
    end

    -- 领取按钮 0 没到条件 1 可领取 2 奖励领完了（领取份数达到上限）3 自己领完了 4 自己积分不够
    local btnY = 40
    local btnX = G_getW(backSprite) - 90

    if taskState == 2 or taskState == 3 then
        local lbStr = getlocal("activity_hadReward")
        if taskState == 2 then
            lbStr = etlocal("backstage30005")
        end
        G_addLb(backSprite, ccp(btnX, btnY + 15), lbStr, fontSize, {anchorCcp=ccp(0.5, 0)})
    else
        local btnStr = getlocal("daily_scene_get")
        local btnPic1, btnPic2 = "common_sg_btn.png", "common_sg_btnDown.png"
        local function getClick()
            local tipStr = ""
            if taskState == 0 then
                tipStr = getlocal("backstage30508")
            elseif taskState == 2 then
                tipStr = getlocal("backstage29012")
            elseif taskState == 3 then
                tipStr = getlocal("backstage10007")
            elseif taskState == 4 then
                tipStr = getlocal("ac_jtkcd_tip1")
            end
    
            if tipStr ~= "" then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            else
                -- 领军团任务奖励
                local function refreshFunc()
                    self:updateUI()
                end
                defenceEnemyVoApi:getAllianceTaskReward(originIndex, refreshFunc)
            end
    
        end
        local btnGet, btnMenu = G_addBtn(backSprite, self.layerNum, ccp(btnX, btnY), btnStr, btnPic1, btnPic2, getClick, {anchorCcp=ccp(0.5,0), touchNum=5})
        if taskState == 0 or taskState == 4 then
            btnGet:setEnabled(false)
        end

    end

    -- 领取份数
    local getNumStr = getlocal("rebelReactor_lb45", {math.max(getLimitNum - hasGotNum, 0), getLimitNum})
    G_addWrapLb(backSprite, ccp(btnX, btnY - 10), getNumStr, G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 1), lbType="center"})
end

-- 任务数据
function defenceEnemyAllianceTaskSD:refreshTaskList()
    self.allTasks = defenceEnemyVoApi:getAllTaskInfo()
end

-- 刷新
function defenceEnemyAllianceTaskSD:updateUI()
    self:refreshTaskList()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function defenceEnemyAllianceTaskSD:dispose()
    self.needScore = nil
    self.tvHeight = nil
    self.layerNum = nil
    self.allTasks = nil
    self.tvLen = nil
    self.tv = nil
    self.tvBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end