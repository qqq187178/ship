-- 联合对抗 邀请助力弹板
acLhdkShareSD=newSmallDialog:new()

function acLhdkShareSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acLhdkShareSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    -- 背景图
    if self.dataTb.bgPic and self.dataTb.bgRect then
        G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight), self.dataTb.bgPic, self.dataTb.bgRect, CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp=ccp(0.5, 1), childNum=0})
    end
    -- 关闭按钮
    if self.dataTb.closePic then
        if self.closeBtn then
            self.closeBtn:setVisible(false)
        end
        if self.closeBtnItem then
            self.closeBtnItem:setEnabled(false)
        end
    
        local function close()
            PlayEffect(audioCfg.mouseClick)
            self:closeNew()
        end
    
        local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-15,self.dialogHeight-10), "", "ac_lhdk_closeBtn.png", "ac_lhdk_closeBtn.png", close, {anchorCcp=ccp(1, 1), childNum=2, touchNum=10})
        self.closeBtnItem = btnClose
        self.closeBtn = btnMenu
    end

    if self.dataTb.titleY and self.titleLb then
        self.titleLb:setPosition(self.dialogWidth/2, self.dataTb.titleY)
    end

    -- 两个分享按钮
    self:addShareBtn()
end

function acLhdkShareSD:addShareBtn()
    local sendBtnPosY = 128
    local function sendReportHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.dataTb.shareCallFunc then
            self.dataTb.shareCallFunc(tag, object)
        end

    end
    local worldItem=GetButtonItem("newUI_shareBtn1.png","newUI_shareBtn1.png","newUI_shareBtn1.png",sendReportHandler,1,getlocal("alliance_send_channel_1"),G_getLS(25,20), 11)
    worldItem:setAnchorPoint(ccp(0.5, 0.5))
    local worldMenu=CCMenu:createWithItem(worldItem);
    worldMenu:setPosition(ccp(self.dialogWidth/2 - 125, sendBtnPosY))
    worldMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(worldMenu)
    tolua.cast(worldItem:getChildByTag(11),"CCLabelTTF"):setPosition(G_getW(worldItem)*0.5, 20)


    local allianceItem=GetButtonItem("newUI_shareBtn2.png","newUI_shareBtn2.png","newUI_shareBtn2.png",sendReportHandler,3,getlocal("alliance_send_channel_2"),G_getLS(25,20), 12)
    allianceItem:setAnchorPoint(ccp(0.5, 0.5))
    local allianceMenu=CCMenu:createWithItem(allianceItem);
    allianceMenu:setPosition(ccp(self.dialogWidth/2 + 125, sendBtnPosY))
    allianceMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(allianceMenu)
    tolua.cast(allianceItem:getChildByTag(12),"CCLabelTTF"):setPosition(G_getW(allianceItem)*0.5, 20)

end

function acLhdkShareSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end