acJjsjsBaodiDialog = smallDialog:new()

function acJjsjsBaodiDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJjsjsBaodiDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_jjsjs_mbjd"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)
    G_addSp(self.bgLayer,ccp(0,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0,1),childNum=0})

    self.curbaodi = vo.bdTimes
    local totalbaodi = cfg.sadNum

    G_addSp(self.bgLayer,ccp(270,260),"acJjsjs_jdbg.png",{anchorCcp=ccp(0.5,0.5)})

    local anchorTb = {
        ccp(0.5,0.5),
        ccp(0.5,0.5)
    }
    for i=1,totalbaodi,1 do
        self["jd"..i] = G_addSp(self.bgLayer,ccp(270,260),"acJjsjs_jd"..i..".png",{anchorCcp=anchorTb[i]})
        if self.curbaodi < i then
            self["jd"..i]:setVisible(false)
        end
    end

    G_addSp(self.bgLayer,ccp(270,210),"acJjsjs_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.baodiLb = G_addLb(self.bgLayer,ccp(270,210),self.curbaodi.."/"..totalbaodi,20,{anchorCcp=ccp(0.5,0.5)})

    if vo.choose and vo.choose > 0 then
        local bdItem = FormatItem(cfg.bp1,nil,true)[vo.choose]
        local clickFun = function()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if bdItem.type == "dmt" and string.sub(bdItem.key,1,1) == "d" then
                dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,bdItem.key,1,nil,nil)
            else
                propInfoDialog:create(sceneGame,bdItem,self.layerNum+1)
            end
            print(self.select)
        end
        self.baodiItem = G_addItem(self.bgLayer,self.layerNum,ccp(270,260),70,bdItem,{anchorCcp=ccp(0.5,0.5),isShowTip=false,isShowNum=true,callFun=clickFun,touchNum=4})
    else
        G_addSp(self.bgLayer,ccp(270,260),"ac_jjsjs_wenhao.png",{anchorCcp=ccp(0.5,0.5)})
    end


    G_addWrapLb(self.bgLayer,ccp(270,80),getlocal("ac_jjsjs_baodiDesc"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    return self.dialogLayer
end