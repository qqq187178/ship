acJjsjsUnlockTqDialog = smallDialog:new()

function acJjsjsUnlockTqDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJjsjsUnlockTqDialog:init(layerNum, dialogSize, acDialog)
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_jjsjs_jstq"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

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

    G_addWrapLb(self.bgLayer,ccp(270,480),getlocal("ac_jjsjs_tqNeed",{cfg.chargeNeed}),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})

    self.yczLb = G_addWrapLb(self.bgLayer,ccp(270,560),getlocal("ac_jjsjs_dqcz",{vo.maxCharge,cfg.chargeNeed}),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    AddProgramTimer(self.bgLayer,ccp(270,520),11,22,"","acJjsjs_barBg.png","acJjsjs_bar.png",33)
    local progress = tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage(vo.maxCharge / cfg.chargeNeed * 100)

    G_addScale9Sp(self.bgLayer,ccp(270,280),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(520,300),{anchorCcp=ccp(0.5,0.5)})

    local tq2 = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsTq2Dialog"
        local sd = acJjsjsTq2Dialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,600),self,false)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addSp(self.bgLayer,ccp(90,370),"acJjsjs_tq1.png",{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(90,280),"","acJjsjs_tq2.png","acJjsjs_tq2.png",tq2,{anchorCcp=ccp(0.5,0.5)})
    self.fdj = G_addSp(self.bgLayer,ccp(110,260),"ac_jjsjs_fdj.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(90,190),"acJjsjs_tq3.png",{anchorCcp=ccp(0.5,0.5)})
    local sc1 = CCScaleTo:create(0.1,1.2)
    local sc2 = CCScaleTo:create(0.2,0.8)
    local sc3 = CCScaleTo:create(0.1,1)
    local acArr = CCArray:create()
    acArr:addObject(sc1)
    acArr:addObject(sc2)
    acArr:addObject(sc3)
    local seq = CCSequence:create(acArr)
    local rep = CCRepeatForever:create(seq)
    self.fdj:runAction(rep)

    G_addWrapLb(self.bgLayer,ccp(170,370),getlocal("ac_jjsjs_tq1",{cfg.beilv}),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.bgLayer,ccp(170,280),getlocal("ac_jjsjs_tq2"),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.bgLayer,ccp(170,190),getlocal("ac_jjsjs_tq3",{cfg.gemCost10 * (1-cfg.discount10), 10 * (1-cfg.discount10)}),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})

    local unlock = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if vo.maxCharge < cfg.chargeNeed then
            local pf = function()
                local function callback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.jjsjs then
                        acJjsjsVoApi:updateData(sData.data.jjsjs)
                        vo = acJjsjsVoApi:getAcVo()
                        progress:setPercentage(vo.maxCharge / cfg.chargeNeed * 100)
                        self.yczLb:setString(getlocal("ac_jjsjs_dqcz",{vo.maxCharge,cfg.chargeNeed}))
                        self.acDialog:refreshLabel()
                    end
                end
                socketHelper:jjsjs_refresh(callback)
            end
            vipVoApi:showRechargeDialog(self.layerNum+1,1,pf)
            do return end
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsTq2Dialog"
        local sd = acJjsjsTq2Dialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,600),self,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local btnStr = getlocal("activity_fbReward_unlock")
    if vo.maxCharge < cfg.chargeNeed then
        btnStr = getlocal("ac_jhxg_tab1_btn2")
    end

    local jsBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,70),btnStr,"newUI_btn5.png","newUI_btn5.png",unlock,{anchorCcp=ccp(0.5,0.5)})
    if vo.unlock == 1 then
        jsBtn:setVisible(false)
    end

    return self.dialogLayer
end