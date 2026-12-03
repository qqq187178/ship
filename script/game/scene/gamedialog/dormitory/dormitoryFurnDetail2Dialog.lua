dormitoryFurnDetail2Dialog = smallDialog:new()

function dormitoryFurnDetail2Dialog:new(fid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.fid = fid
    
    return nc
end

function dormitoryFurnDetail2Dialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_jjxq"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-24)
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

    G_addSp(self.bgLayer,ccp(280,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    local vo = dormitoryVoApi:getFurnVoById(self.fid)
    local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)

    local pic = dormitoryVoApi:getFurnInDetail(self.fid)
    pic:setPosition(130,self.bgSize.height-150)
    pic:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(pic)

    G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-100),getlocal("dormitory_"..vo.FID.."_name")..(vo.lv>0 and "+"..vo.lv or ""),G_getLS(20,16),280,{anchorCcp=ccp(0,0.5),fColor=G_ColorBlue})
    G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-140),getlocal("dormitory_mgd",{dormitoryVoApi:getFurnMgd(self.fid)}),G_getLS(20,16),200,{anchorCcp=ccp(0,0.5)})

    local attr = dormitoryVoApi:getFurnAttr(self.fid)
    for k,v in pairs(attr) do
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
        nameStr:setPosition(260,self.bgSize.height-140-40*k)
        self.bgLayer:addChild(nameStr)
        valueStr:setPosition(260+nameStr:getContentSize().width*0.7,self.bgSize.height-140-40*k)
        self.bgLayer:addChild(valueStr)
        -- G_addLb(self.bgLayer,ccp(280,self.bgSize.height-160-40*k),dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end

    if cfg.shipType then
        local spAttr = dormitoryVoApi:getFurnSpAttr(self.fid)[1]
        local str = dormitoryVoApi:formatSpAttr(Split(spAttr[4],"_")[#Split(spAttr[4],"_")],cfg.shipType,cfg.quality == 6 and spAttr[2][vo.lv+1] or spAttr[2],vo.lv)
        self.spAttrStr = G_addWrapLb(self.bgLayer,ccp(280,self.bgSize.height-300),str,G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        G_addSp(self.bgLayer,ccp(80,self.bgSize.height-300),"dormitory_shipType"..cfg.shipType..".png",{anchorCcp=ccp(0.5,0.5)})
    end

    return self.dialogLayer
end