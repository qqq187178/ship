superEquipUsePropDialog = smallDialog:new()

function superEquipUsePropDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function superEquipUsePropDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("superEquip_useProp"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-22)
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
    G_addSp(self.bgLayer, ccp(self.bgSize.width*0.5, self.bgSize.height-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})

    -- G_addSp(self.bgLayer,ccp(80,280),"propIcon_p7170.png",{anchorCcp=ccp(0.5,0.5)})
    -- local itemNum = 0
    -- self.numLb = G_addLb(self.bgLayer,ccp(120,240),"x"..itemNum,18,{anchorCcp=ccp(0.5,0.5)})

    local itemNum = bagVoApi:getItemNumId(7170)
    local item = FormatItem({p={{p7170=itemNum,index=1}}})[1]
    self.itemPic = G_addItem(self.bgLayer,self.layerNum,ccp(80,260),100,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true})

    G_addWrapLb(self.bgLayer,ccp(150,280),getlocal("sample_prop_name_7170"),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.bgLayer,ccp(150,220),getlocal("sample_prop_des_7170"),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})

    local useOne = function()
        if itemNum == 0 then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end
        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.sequip then
                    superEquipVoApi:initData(sData.data.sequip)
                    self.acDialog:update(self.acDialog.showIndex)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal("sample_prop_name_7170")}),28)
                    self:close()
                end
            end
        end
        socketHelper:useProc(7170,nil,cb,nil,nil,1)
    end

    local useAll = function()
        if itemNum == 0 then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end
        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.sequip then
                    superEquipVoApi:initData(sData.data.sequip)
                    self.acDialog:update(self.acDialog.showIndex)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal("sample_prop_name_7170")}),28)
                    self:close()
                end
            end
        end
        socketHelper:useProc(7170,nil,cb,nil,nil,itemNum)
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(150,60),getlocal("superEquip_useOne"),"newUI_btn5.png","newUI_btn5.png",useOne,{anchorCcp=ccp(0.5,0.5)})

    G_addBtn(self.bgLayer,self.layerNum,ccp(390,60),getlocal("superEquip_useAll"),"newUI_btn4.png","newUI_btn4.png",useAll,{anchorCcp=ccp(0.5,0.5)})
    
    return self.dialogLayer
end