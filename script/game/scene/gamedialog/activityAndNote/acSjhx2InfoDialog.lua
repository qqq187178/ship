acSjhx2InfoDialog = smallDialog:new()

function acSjhx2InfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acSjhx2InfoDialog:init(layerNum, dialogSize, acDialog)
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
            print(self.tv:getRecordPoint().y)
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

    local titleLb = GetTTFLabelWrap(getlocal("ac_sjhx2_hdxq"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    local itemList = {u={r1=100,r2=100,r3=100,r4=100,r5=100}}
    local items = FormatItem(itemList)
    local posY = 700
    for k,v in pairs(items) do
        G_addItem(self.bgLayer,self.layerNum,ccp(50,posY),60,v,{anchorCcp=ccp(0.5,0.5)})
        AddProgramTimer(self.bgLayer,ccp(120,posY),11,12,v.num.."/"..500,"newUI_proBkg.png","newUI_pro.png",13,1,1,255,20)
        posY = posY - 80
    end

    G_addLabelView(self.bgLayer,self.layerNum,ccp(10,0),CCSizeMake(540,100),getlocal("ac_sjhx2_info"),{anchorCcp=ccp(0,0)})

    return self.dialogLayer
end