acQcbsPhjlDialog = smallDialog:new()

function acQcbsPhjlDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acQcbsPhjlDialog:init(layerNum,dialogSize)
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
    local rect=CCSizeMake(640,200)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,500))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,200)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,-480))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

	local vo=acQcbsVoApi:getVo()
	local acCfg = acQcbsVoApi:getCfg()
	-- self.reward = FormatItem(acCfg.rewardList[key], true, true) -- 奖励配置
	self.cellHight = 140
	self.itemWidth = 130

    local titleLb = GetTTFLabelWrap(getlocal("ac_qcbs_phjl"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

function acQcbsPhjlDialog:tvHandler(cell,idx,cellH)
    -- local bgStr = "ac_qcbs_phjl.png"
    -- local bg = G_addScale9Sp(cell,ccp(8,0),bgStr,CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-16,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
    local bg = G_addScale9Sp(cell,ccp(8,0),"bagItemBg2.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-16,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
    local acCfg = acQcbsVoApi:getCfg()
    local rankCfg = acCfg.rankList[idx+1]
    local ranks = rankCfg.rank
    local rankTitle = "";
    if ranks[1] == ranks[2] then
        rankTitle = getlocal("ac_qcbs_phjl1",{ranks[1]})
    else
        rankTitle = getlocal("ac_qcbs_phjl2",{ranks[1],ranks[2]})
    end

    G_addSp(cell,ccp(10,cellH-10),"ac_qcbs_new_titleBg.png",{anchorCcp=ccp(0,1)})

    G_addLb(cell,ccp(20,cellH-10),rankTitle,20,{anchorCcp=ccp(0,1)})
    local rewards = FormatItem(rankCfg.r,nil,true)
    local initX = 30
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

function acQcbsPhjlDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end