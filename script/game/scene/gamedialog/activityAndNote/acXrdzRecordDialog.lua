acXrdzRecordDialog = smallDialog:new()

function acXrdzRecordDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.data = data
    return nc
end

function acXrdzRecordDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("serverwar_point_record"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    if self.data == nil then
        self.data = {
            {
                "2022-01-01",
                1,
                1
            },
            {
                "2022-01-01",
                1,
                1
            },
            {
                "2022-01-01",
                1,
                1
            },
        }
    end

    G_addScale9Sp(self.bgLayer,ccp(270,self.bgSize.height-80),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,30),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(50,self.bgSize.height-80),getlocal("alliance_event_time"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(250,self.bgSize.height-80),getlocal("rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(470,self.bgSize.height-80),getlocal("serverwar_point"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    
    if #self.data == 0 then
        G_addWrapLb(self.bgLayer,ccp(270,400),getlocal("serverWarLocal_noData"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    end

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(self.bgLayer,ccp(10,80),self.layerNum,CCSizeMake(520,self.bgSize.height-180),callfun,callfun2,40,#self.data,{anchorCcp=ccp(0,0)})

    return self.dialogLayer
end

function acXrdzRecordDialog:tvHandler(cell,idx,cellH)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    G_addScale9Sp(cell,ccp(0,0),"ac_xrdz_logBg.png",CCRect(0,0,0,0),CCSizeMake(520,cellH-2),{anchorCcp=ccp(0,0)})
    local rec = self.data[idx+1]
    G_addLb(cell,ccp(20,20),G_getDataTimeStr(rec[1]),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(240,20),rec[3],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(460,20),"+"..cfg.rankPoint[rec[3]],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
end