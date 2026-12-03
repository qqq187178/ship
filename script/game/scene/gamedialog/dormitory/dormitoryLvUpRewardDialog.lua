dormitoryLvUpRewardDialog = smallDialog:new()

function dormitoryLvUpRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dormitoryLvUpRewardDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_sjjl"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-75),getlocal("dormitory_sxjczdjzglsz"),G_getLS(22,18),400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=G_ColorBlue})

    -- G_addLb(self.bgLayer,ccp(50,self.bgSize.height-100),getlocal("RankScene_level"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(self.bgLayer,ccp(160,self.bgSize.height-100),getlocal("allianceDomain_main_add"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(self.bgLayer,ccp(360,self.bgSize.height-100),getlocal("award"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    
    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(dialogBg,ccp(0,20),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-120),callFunc,callFun2,120,100,{anchorCcp=ccp(0,0)})

    local firstCanGet = 0
    for k,v in pairs(dormitoryVoApi:getRewardLv()) do
        if v == 0 then
            firstCanGet = k
            break
        end
    end

    if firstCanGet > 0 then
        self.tv:recoverToRecordPoint(CCPointMake(0,math.min(-120*(96-firstCanGet)-10,0)))
    else
        self.tv:recoverToRecordPoint(CCPointMake(0,math.min(-120*(96-(dormitoryVoApi:getManagerLv()+1))-10,0)))
    end
    return self.dialogLayer
end

function dormitoryLvUpRewardDialog:tvHandler(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(2,2),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-4,cellH-4),{anchorCcp=ccp(0,0),childNum=1})
    
    G_addLb(cell,ccp(50,60),"LV."..(idx+1),18,{anchorCcp=ccp(0.5,0.5),childNum=2})

    local attr = dormitoryVoApi:getManagerAttrLv(idx+1)
    local initY = cellH/2 + (#attr-1)*15
    for k,v in pairs(attr) do
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v,16)
        nameStr:setPosition(120,initY)
        cell:addChild(nameStr,2)
        valueStr:setPosition(120+nameStr:getContentSize().width*0.7,initY)
        cell:addChild(valueStr,2)
        -- G_addLb(cell,ccp(150,initY),dormitoryVoApi:getAttUpStr(v),18,{anchorCcp=ccp(0.5,0.5)})
        initY = initY-30
    end

    local reward = FormatItem(dormitoryVoApi:getManageMent()[idx+1].r)
    -- local initX = 280
    -- for k,v in pairs(reward) do
    --     G_addItem(cell,self.layerNum,ccp(initX,60),70,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    --     initX = initX+80
    -- end

    local firstPosX = 287.5
    for k,v in pairs(reward) do
        local icon = G_getItemIcon(v,65,true,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
        icon:setPosition(ccp(firstPosX+75*(k-1),cellH*0.5))
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(icon,2)
    end
    if #reward > 0 then
        local lqfunc = function()
            if idx+1 > dormitoryVoApi:getManagerLv() then
                G_showTipsDialog(getlocal("backstage301"))
            else
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                        if sData.data.reward then
                            FormatItem2(sData.data.reward,true,true)
                        end
                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                        self.acDialog:setLvUpMsg()
                    end
                end
                socketHelper:dormitory_reward(idx+1,cb)
            end
        end
        local lqbtn,lqMenu,lqLb = G_addBtn(cell,self.layerNum,ccp(470,60),"","dormitory_getRewardBtn.png","dormitory_getRewardBtn.png",lqfunc,{anchorCcp=ccp(0.5,0.5)})

        local hasgot = dormitoryVoApi:getRewardLv()[idx+1]

        if hasgot == 1 then
            -- lqLb:setString(getlocal("activity_hadReward"))
            lqbtn:setVisible(false)
            G_addSp(cell,ccp(470,60),"dormitory_duigou.png",{anchorCcp=ccp(0.5,0.5)})
        end

        if idx+1 > dormitoryVoApi:getManagerLv() then
            lqbtn:setEnabled(false) 
        end
    end
end