acSjhx2BuyDialog=smallDialog:new()

function acSjhx2BuyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acSjhx2BuyDialog:init(layerNum, dialogSize, acDialog, cb)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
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

    local titleLb = GetTTFLabelWrap(getlocal("ac_sjhx2_gmyw"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-50),"ac_sjhx2_boardBg.png",{anchorCcp=ccp(0.5,1),childNum=0})

    G_addItem(self.bgLayer,self.layerNum,ccp(270,280),100,FormatItem({sjhx2={p1=1}})[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})

    G_addWrapLb(self.bgLayer,ccp(270,130),getlocal("ac_sjhx2_costgem",{cfg.netcost * (cfg.costnum - vo.p1)}),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local confirm = function()
        local nowDiamond = playerVoApi:getGems()
        if nowDiamond < cfg.netcost * (cfg.costnum - vo.p1) then
            G_showTipsDialog(getlocal("notEnoughGem"))
            do return end
        end
        cb()
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,36),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",confirm,{anchorCcp=ccp(0.5,0)})

    G_addBtn(self.bgLayer,self.layerNum,ccp(400,36),getlocal("cancel"),"newUI_btn4.png","newUI_btn4.png",nilFunc,{anchorCcp=ccp(0.5,0)})
    
    return self.dialogLayer
end