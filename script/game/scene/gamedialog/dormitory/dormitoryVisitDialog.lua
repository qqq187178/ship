dormitoryVisitDialog = smallDialog:new()

function dormitoryVisitDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dormitoryVisitDialog:init(layerNum,dialogSize,acDialog,vList,logList)
    self.layerNum = layerNum
    self.acDialog = acDialog
    self.vList = vList
    self.logList = logList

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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_visit"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("dormitory_cha.png","dormitory_cha.png","dormitory_cha.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    self.visitNode = CCNode:create()
    self.visitNode:setPosition(0,0)
    self.bgLayer:addChild(self.visitNode)
    self.logNode = CCNode:create()
    self.logNode:setPosition(0,0)
    self.bgLayer:addChild(self.logNode)

    local visitCb = function()
        self.visitNode:setPosition(0,0)
        self.logNode:setPosition(9999,0)
    end

    local logCb = function()
        self.visitNode:setPosition(9999,0)
        self.logNode:setPosition(0,0)
    end

    local btnStrTb = {
        {tabText = getlocal("dormitory_visitFriend")},
        {tabText = getlocal("dormitory_sweepLog")},
    }

    local tabCb = function(idx)
        if idx == 1 then
            visitCb()
        elseif idx == 2 then
            logCb()
        end
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "dormitory_tabbtn2.png", "dormitory_tabbtn1.png", 4,22,{col1=ccc3(255,255,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(6, self.bgSize.height-105)
    multiTab:setParent(self.bgLayer, 2)
    multiTab:tabClick(1)

    -- G_addBtn(self.bgLayer,self.layerNum,ccp(220,self.bgSize.height-80),getlocal("dormitory_visitFriend"),"newUI_btn5.png","newUI_btn5.png",visitCb,{anchorCcp=ccp(0.5,0.5)})
    
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(420,self.bgSize.height-80),getlocal("dormitory_sweepLog"),"newUI_btn5.png","newUI_btn5.png",logCb,{anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(self.visitNode,ccp(270,self.bgSize.height-135),getlocal("dormitory_jtkdscs",{dormitoryVoApi:getTodayVisitNum(),dormitoryVoApi:getMaxVisitNum()}),G_getLS(22,18),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addWrapLb(self.logNode,ccp(270,self.bgSize.height-135),getlocal("dormitory_dsjlzdbc",{20}),G_getLS(22,18),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local cb1_1 = function(cell,idx,cellH)
        self:tvHandler1(cell,idx,cellH)
    end

    local cb1_2 = function(isMoved)
        self.isMoved = isMoved
    end

    self.tv1 = G_addTv(self.visitNode,ccp(8,20),self.layerNum,CCSizeMake(524,self.bgSize.height-180),cb1_1,cb1_2,66,#self.vList,{anchorCcp=ccp(0,0)})

    local cb2_1 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end

    local cb2_2 = function(isMoved)
        self.isMoved = isMoved
    end
    if #self.logList == 0 then
        G_addLb(self.logNode,ccp(270,300),getlocal("dormitory_wdsjl"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    self.tv2 = G_addTv(self.logNode,ccp(8,20),self.layerNum,CCSizeMake(524,self.bgSize.height-180),cb2_1,cb2_2,86,#self.logList,{anchorCcp=ccp(0,0)})

    self.logNode:setPosition(9999,0)

    return self.dialogLayer
end

function dormitoryVisitDialog:tvHandler1(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(0,1),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,cellH-2),{anchorCcp=ccp(0,0)})
    local head = playerVoApi:getPlayerPhotoSpGroup(self.vList[idx+1][3],{self.vList[idx+1][4],self.vList[idx+1][5]},"Icon_BG.png",nil)
    head:setPosition(ccp(50,cellH/2))
    head:setScale(0.7)
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    cell:addChild(head,2)
    local sweeped = false
    G_addLb(cell,ccp(180,cellH/2),self.vList[idx+1][2],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    if self.vList[idx+1][6] == 2 then
        G_addLb(cell,ccp(350,cellH/2),getlocal("not_open"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorRed})
    elseif self.vList[idx+1][6] == 1 then
        G_addLb(cell,ccp(350,cellH/2),getlocal("dormitory_jryds"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorGreenNew})
        sweeped = true
    end
    local visit = function()
        if dormitoryVoApi:isVisit() == true then
            self.acDialog:close()
        end
        dormitoryVoApi:gotoOthersDormitory(self.layerNum+1,self.vList[idx+1][1],sweeped)
        self:close()
    end
    local visitbtn = G_addBtn(cell,self.layerNum,ccp(450,cellH/2),"","dormitory_visitGoBtn.png","dormitory_visitGoBtn.png",visit,{anchorCcp=ccp(0.5,0.5),scale=1.2})
    if self.vList[idx+1][6] == 2 then
        visitbtn:setEnabled(false)
    end
end

function dormitoryVisitDialog:tvHandler2(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(0,1),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,cellH-2),{anchorCcp=ccp(0,0)})
    local head = playerVoApi:getPlayerPhotoSpGroup(self.logList[idx+1][3],{self.logList[idx+1][4],self.logList[idx+1][5]},"Icon_BG.png",nil)
    head:setPosition(ccp(50,cellH/2))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setScale(0.7)
    head:setOpacity(255)
    cell:addChild(head,2)
    G_addLb(cell,ccp(110,60),self.logList[idx+1][2],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local timeLb = G_addLb(cell,ccp(290,60),G_getDataTimeStr(self.logList[idx+1][6]),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(110,30),getlocal("dormitory_sweepLogDesc",{getlocal("dormitory_room"..self.logList[idx+1][8])}),G_getLS(20,16),{anchorCcp=ccp(0,0.5),fColor=G_ColorOrange2})
    local item = FormatItem(self.logList[idx+1][7])
    if item[1].type == "u" then
        G_addSp(cell,ccp(470,cellH/2),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    end
    G_addItem(cell,self.layerNum,ccp(470,cellH/2),50,item[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true,numSize=14})
end