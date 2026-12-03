acQcbsRewardDialog = smallDialog:new()

function acQcbsRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acQcbsRewardDialog:init(layerNum, dialogSize, acDialog, reward)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.reward = reward
    G_dayin(self.reward)
    local vo = acQcbsVoApi:getVo()
    local cfg = acQcbsVoApi:getCfg()

    self.dialogLayer=CCLayer:create()
    self.bgSize=dialogSize

    -- local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	-- self.bgLayer=dialogBg
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- self.bgSize=dialogSize
	-- self.bgLayer:setContentSize(self.bgSize)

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
	
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    self.bgLayer = G_addScale9Sp(self.dialogLayer,ccp(0,0),"ac_qcbs_board.png",CCRect(100,100,1,1),dialogSize,{anchorCcp=ccp(0.5,0.5)})
    local vo = acQcbsVoApi:getAcVo()
    local str = getlocal("ac_qcbs_rewardTitle")
    if vo.appear > 1 then
        str = getlocal("ac_qcbs_rewardTitle_v" .. vo.appear)
    end
    G_addLb(self.bgLayer,ccp(self.dialogSize.width/2,self.dialogSize.height-50),str,50,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorYellow})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved = isMoved        
    end

    G_addTv(self.bgLayer,ccp(0,80),self.layerNum,CCSizeMake(self.dialogSize.width,self.dialogSize.height-170),callfun,callfun2,150,#reward,{anchorCcp=ccp(0,0)})
    return self.dialogLayer
end

function acQcbsRewardDialog:tvHandler(cell,idx,cellH)
    local reward = self.reward[idx+1]
    G_addSp(cell,ccp(30,130),"ac_qcbs_wordBar.png",{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(cell,ccp(80,130),reward.title.str,G_getLS(20,16),500,{anchorCcp=ccp(0,0.5)})
    local initX = 100
    local initY = 55
    for i=1,#reward.reward,1 do
        G_addItem(cell,self.layerNum,ccp(initX,initY),100,reward.reward[i],{isShowNum = true,anchorCcp=ccp(0.5,0.5)})
        initX = initX+110
    end
end