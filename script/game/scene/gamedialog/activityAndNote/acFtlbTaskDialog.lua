acFtlbTaskDialog = smallDialog:new()

function acFtlbTaskDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFtlbTaskDialog:init(layerNum,dialogSize,acDialog)
    base:addNeedRefresh(self)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("ac_ftlb_task"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local tvH = 120
    self.btns = {}
    self.btnLbs = {}
    self.tv = G_addTv(dialogBg,ccp(0,20),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-80),callFunc,callFun2,tvH,#cfg.taskList,{anchorCcp=ccp(0,0)})

    return self.dialogLayer
end

function acFtlbTaskDialog:tvHandler(cell,idx,cellH)
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    local curTaskCfg = cfg.taskList[idx+1]

    G_addScale9Sp(cell,ccp(0,0),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width,cellH-5),{anchorCcp=ccp(0,0)})

    local reward = FormatItem(curTaskCfg.reward)
    local initX = 60
    local initY = cellH/2-10
    for k,v in pairs(reward) do
        local item = G_addItem(cell,self.layerNum,ccp(initX,initY),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,isShowTIp=true})
        initX = initX+90
    end

    local num1= 0
    local taskLimit = 999
    if curTaskCfg.taskLimit then
        taskLimit = curTaskCfg.taskLimit
    end
    if vo and vo.taskList then
        num1 = vo.taskList[curTaskCfg.index][1] - vo.taskList[curTaskCfg.index][2]*curTaskCfg.value--进度
    end
    local num2 = curTaskCfg.value--要求目标
    local rewardNum = math.min(math.floor(num1/num2),taskLimit)
    if num1 > num2 or (vo and vo.taskList and vo.taskList[curTaskCfg.index][2] >= taskLimit) then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end
    local params = {FormatNumber(num1),FormatNumber(num2)}
    if curTaskCfg.type == "cj3" then
        params = {FormatNumber(num2),curTaskCfg.value2,FormatNumber(num1)}
    end
    if curTaskCfg.type == "sc" then
        params = {FormatNumber(num1),FormatNumber(num2),curTaskCfg.quality}
    end
    if curTaskCfg.type == "jg" then
        params = {FormatNumber(num2),FormatNumber(num1)}
    end
    local taskStr = G_getTaskName(curTaskCfg.type,params)
    G_addWrapLb(cell, ccp(120,cellH/2), taskStr, G_getLS(20,16), 220, {anchorCcp=ccp(0,0.5)})

    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.ftlb then
                acFtlbVoApi:updateData(sData.data.ftlb) 
                -- acFtlbDialog:updateFtb()
                self.acDialog:updateFtb()
                self.btns[idx+1]:setEnabled(false)
                self.btnLbs[idx+1]:setString(getlocal("activity_hadReward"))
                self.acDialog:updateRp()
                G_dadian2("ac_ftlb_task"..(idx+1),1)
                -- cell:getChildByTag(99):setEnabled(false)
                -- cell:getChildByTag(999):setString(getlocal("activity_hadReward"))
            end
            if ret == true and sData.data.rewards then
                FormatItem2(sData.data.rewards,false,true)
            end
        end
        socketHelper:ftlb_task(curTaskCfg.index,realSwitchSubTab)
    end

    local function goTo()
        G_goToDialog(curTaskCfg.type, self.layerNum, true)
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn1.png"
    local btnCallFun = goTo
    local btnEnable = true
    

    if vo and vo.taskList and vo.taskList[curTaskCfg.index][2] >= taskLimit then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn2.png"
        btnCallFun = getReward
        btnEnable = false
    elseif num1 >= num2 then
        btnStr = getlocal("ac_activeTask_btnLb",{rewardNum})
        btnPic = "newUI_btn2.png"
        btnCallFun = getReward
        btnEnable = true
    end

    local taskBtn ,menu,btnLabel = G_addBtn(cell, self.layerNum, ccp(self.bgSize.width-10,cellH/2-10), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
    self.btns[idx+1] = taskBtn
    self.btnLbs[idx+1] = btnLabel
    -- taskBtn:setTag(99)
    -- btnLabel:setTag(999)
end