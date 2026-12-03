acZlcbPhjlDialog = smallDialog:new()

function acZlcbPhjlDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZlcbPhjlDialog:init(layerNum,dialogSize)
    self.layerNum = layerNum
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
    local rect=CCSizeMake(640,G_SH)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(1)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,500)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,500))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,500)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,-480))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

	local vo=acZlcbVoApi:getAcVo()
	local acCfg = acZlcbVoApi:getCfg()
	-- self.reward = FormatItem(acCfg.rewardList[key], true, true) -- 奖励配置
	self.cellHight = 140
	self.itemWidth = 130

    local titleLb = GetTTFLabelWrap(getlocal("ac_zlcb_phjl"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(self.bgLayer,ccp(0,20),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-80),callFun,callFun2,180,#acCfg.rankList)
    return self.dialogLayer
end

function acZlcbPhjlDialog:tvHandler(cell,idx,cellH)
    local bgStr = "ac_zlcb_phjl.png"
    local bg = G_addScale9Sp(cell,ccp(8,0),bgStr,CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-16,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
    local acCfg = acZlcbVoApi:getCfg()
    local rankCfg = acCfg.rankList[idx+1]
    local rankStr = rankCfg.rank
    local ranks = loadstring("return "..rankStr)()
    local rankTitle = "";
    if #ranks == 1 then
        rankTitle = getlocal("ac_zlcb_pmjl1",{ranks[1]})
    elseif #ranks == 2 then
        rankTitle = getlocal("ac_zlcb_pmjl2",{ranks[1],ranks[2]})
    end

    if idx == 0 then
        G_addScale9Sp(cell,ccp(self.bgSize.width/2+8,cellH-10),"ac_zlcb_phjl_1st.png",CCRect(1,30,1,1),CCSizeMake(500,170),{anchorCcp=ccp(0.5,1),childNum=0})
    elseif idx == 1 then
        G_addScale9Sp(cell,ccp(self.bgSize.width/2+8,cellH-10),"ac_zlcb_phjl_2nd.png",CCRect(1,30,1,1),CCSizeMake(500,170),{anchorCcp=ccp(0.5,1),childNum=0})
    elseif idx == 2 then
        G_addScale9Sp(cell,ccp(self.bgSize.width/2+8,cellH-10),"ac_zlcb_phjl_3rd.png",CCRect(1,30,1,1),CCSizeMake(500,170),{anchorCcp=ccp(0.5,1),childNum=0}) 
    else
        G_addScale9Sp(cell,ccp(self.bgSize.width/2,cellH-10),"ac_zlcb_phjl_title.png",CCRect(0,0,0,0),CCSizeMake(250,30),{anchorCcp=ccp(0.5,1),childNum=0})
    end

    G_addLb(cell,ccp(self.bgSize.width/2,cellH-10),rankTitle,20,{anchorCcp=ccp(0.5,1)})
    local rewards = FormatItem(rankCfg.r,nil,true)
    local initX = self.bgSize.width/2-120*(#rewards/2)
    local initY = 15
    local function isShowInfo( ... )
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        end
        return false
    end
    for k,v in pairs(rewards) do
        local itemIcon = G_getItemIcon(v,100,true,self.layerNum+1,isShowInfo,nil,nil,nil,nil,true,100,18,false,true)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        itemIcon:setAnchorPoint(ccp(0,0))
        itemIcon:setPosition(ccp(initX,initY))
        itemIcon:setTag(k + 10)
        cell:addChild(itemIcon)
        -- G_addItem(cell,self.layerNum,ccp(initX,initY),100,v,{anchorCcp=ccp(0,0),isShowNum=true})
        initX = initX+120
    end
end

function acZlcbPhjlDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end