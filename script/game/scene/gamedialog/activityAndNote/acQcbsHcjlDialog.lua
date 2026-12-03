acQcbsHcjlDialog = smallDialog:new()

function acQcbsHcjlDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
    
end

function acQcbsHcjlDialog:init(layerNum, dialogSize, acDialog)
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

    local p1 = FormatItem(acCfg.hrpool,nil,true)
    local p2 = FormatItem(acCfg.nrpool,nil,true)
    for k,v in pairs(p2) do
        table.insert(p1,v)
    end

    self.rewards = p1
    local vo = acQcbsVoApi:getAcVo()
    local str = getlocal("ac_qcbs_hcbskhd")
    if vo.appear > 1 then
        str = getlocal("ac_qcbs_hcbskhd_v" .. vo.appear)
    end
    G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-80),str,G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(self.bgLayer,ccp(0,20),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-120),callFun,callFun2,100,math.ceil(#p1/5))
    return self.dialogLayer
end

function acQcbsHcjlDialog:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        local reward = self.rewards[idx*5+i]
        if not reward then
            do return end
        end
        G_addItem(cell,self.layerNum,ccp(100*i-30,50),80,reward,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
end