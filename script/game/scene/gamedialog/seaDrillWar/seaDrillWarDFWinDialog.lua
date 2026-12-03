seaDrillWarDFWinDialog = smallDialog:new()

function seaDrillWarDFWinDialog:new(score)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.score = score
    return nc
end

function seaDrillWarDFWinDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    dialogBg:setOpacity(1)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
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

    G_addSp_noPlist(self.dialogLayer,"public/seaDrillWar/seaDrillWar_eventBkg.jpg",ccp(0,0),{anchorCcp=ccp(0.5,0.5)})
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local reportR = seaDrillWarVoApi:getData("reportr")
    local title = getlocal("fight_content_result_win")
    local bgSp = "seaDrillWar_winBg.png"
    if reportR == -1 then
        title = getlocal("fight_content_result_defeat")
        bgSp = "seaDrillWar_loseBg.png"
    end

    G_addScale9Sp(self.bgLayer,ccp(0,0),bgSp,CCRect(0,285,1,15),CCSizeMake(640,359),{anchorCcp=ccp(0,0)})
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-70),title,G_getLS(26,22),{anchorCcp=ccp(0.5,0.5)})

    -- G_addLb(self.bgLayer,ccp(320,100),getlocal("seaDrillWar_dfWin",{self.score}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(320,100),getlocal("seaDrillWar_dfWin"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    local prescore = tostring(seaDrillWarVoApi:getData("curScore") - seaDrillWarVoApi:getData("prescore"))
    local addScore = tostring(seaDrillWarVoApi:getData("prescore"))

    for i=1,#prescore,1 do
        local numSp = "seaDrillWar_rateNum"..string.sub(prescore,i,i)..".png"
        G_addSp(self.bgLayer,ccp(310+23*i,100),numSp,{anchorCcp=ccp(0.5,0.5),scale=0.4})
    end
    G_addSp(self.bgLayer,ccp(310+23*(#prescore+1),100),"seaDrillWar_rateAdd.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})

    local initX2 = 310+23*(#prescore+1)
    for i=1,#addScore,1 do
        local numSp = "seaDrillWar_rateNum"..string.sub(addScore,i,i)..".png"
        G_addSp(self.bgLayer,ccp(initX2+26*i,100),numSp,{anchorCcp=ccp(0.5,0.5),scale=0.6})
    end

    return self.dialogLayer
end