warStatueSmallDialog=smallDialog:new()

function warStatueSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function warStatueSmallDialog:showHeroBuffDialog(sid,hid,layerNum,callback)
	local dialog=warStatueSmallDialog:new()
	dialog:initHeroBuffDialog(sid,hid,layerNum,callback)
	return dialog
end

function warStatueSmallDialog:showUpgradeBuffDialog(lastStatueVo,statueVo,layerNum,callback)
	local dialog=warStatueSmallDialog:new()
	dialog:initUpgradeBuffDialog(lastStatueVo,statueVo,layerNum,callback)
	return dialog
end

function warStatueSmallDialog:initHeroBuffDialog(sid,hid,layerNum,callback)
	self.isTouch=false
    self.isUseAmi=true
    self.layerNum=layerNum

    local dialogWidth,dialogHeight=560,200
    local scfg=statueCfg.arr1[sid]
    local heroBuffCfg=scfg[hid]

    local statueList=warStatueVoApi:getStatueList()
    local statueVo=statueList[sid]
    local colorLv=statueVo.hero[hid] or 0
    
    local labelSize,iconHeight=24,70
    local bg1 = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
    local bg2 = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")

    local buffDescLb1=GetTTFLabel(getlocal("heroColorBuffEffectStr1"),labelSize)
    local buffDescLb2=GetTTFLabel(getlocal("heroColorBuffEffectStr2"),labelSize)
    dialogHeight=dialogHeight+bg1:getContentSize().height+bg2:getContentSize().height+80+2*iconHeight

    local function close()
    	self:close()
    end
    self.bgSize=CCSizeMake(dialogWidth,dialogHeight)

    local dialogBg=G_getNewDialogBg(self.bgSize,getlocal("heroColorBuffTitle"),24,nil,self.layerNum,true,close)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)


    local function nilFunc()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height-150))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(2,100))

    bg1:setAnchorPoint(ccp(0,1))
    bg2:setAnchorPoint(ccp(0,1))
    bg1:setPosition(10,dialogHeight-50)
    bg2:setPosition(10,bg1:getPositionY()-bg1:getContentSize().height-iconHeight-60)
    self.bgLayer:addChild(bg1)
    self.bgLayer:addChild(bg2)

    buffDescLb1:setAnchorPoint(ccp(0,0.5))
    buffDescLb1:setPosition(20,bg1:getContentSize().height/2)
    bg1:addChild(buffDescLb1)
    buffDescLb2:setAnchorPoint(ccp(0,0.5))
    buffDescLb2:setPosition(20,bg2:getContentSize().height/2)
    bg2:addChild(buffDescLb2)

    local spaceW=30
    local firstPosX=(self.bgSize.width-5*iconHeight-4*spaceW)*0.5
    for k,v in pairs(heroBuffCfg) do
       for kk,buffValue in pairs(v) do
            local posY=0
            if kk==1 then
                posY=bg1:getPositionY()-iconHeight*0.5-bg1:getContentSize().height*0.5-30
            else
                posY=bg2:getPositionY()-iconHeight*0.5-bg2:getContentSize().height*0.5-30
            end
            local iconSp=CCSprite:createWithSpriteFrameName("warstatue_star"..k..".png")
            iconSp:setPosition(firstPosX+(2*k-1)*iconHeight*0.5+(k-1)*spaceW,posY)
            local maxScale1=iconHeight/iconSp:getContentSize().height
            local minScale1=0.9*maxScale1
            iconSp:setScale(minScale1)
            self.bgLayer:addChild(iconSp)

            local buffColor=G_ColorWhite
            if k==colorLv then
                local lightSp=CCSprite:createWithSpriteFrameName("warstatue_star.png")
                lightSp:setPosition(iconSp:getPosition())
                local maxScale2=(iconHeight+6)/lightSp:getContentSize().height
                local minScale2=0.9*maxScale2
                lightSp:setScale(minScale2)
                lightSp:setOpacity(0)
                self.bgLayer:addChild(lightSp)
                local blendFunc=ccBlendFunc:new()
                blendFunc.src=GL_SRC_ALPHA
                blendFunc.dst=GL_ONE
                lightSp:setBlendFunc(blendFunc)

                local at=0.5
                local acArr=CCArray:create()
                local fadeTo1=CCFadeTo:create(at,140)
                local fadeTo2=CCFadeTo:create(at,0)
                acArr:addObject(fadeTo1)
                acArr:addObject(fadeTo2)
                local seq=CCSequence:create(acArr)
                local repeatAc=CCRepeatForever:create(seq)
                lightSp:runAction(repeatAc)

                for i=1,2 do
                    local actionSp=lightSp
                    local maxScale,minScale=maxScale2,minScale2
                    if i==1 then
                        actionSp=iconSp
                        maxScale,minScale=maxScale1,minScale1
                    end
                    local acArr=CCArray:create()
                    local scaleTo1=CCScaleTo:create(at,maxScale)
                    local scaleTo2=CCScaleTo:create(at,minScale)
                    acArr:addObject(scaleTo1)
                    acArr:addObject(scaleTo2)
                    local seq=CCSequence:create(acArr)
                    local repeatAc=CCRepeatForever:create(seq)
                    actionSp:runAction(repeatAc)
                end
                buffColor=G_ColorGreen
            end

            local buffLb=GetTTFLabel((buffValue*100).."%",18)
            buffLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()- iconHeight/2 - 20)
            self.bgLayer:addChild(buffLb,3)
            buffLb:setColor(buffColor)
       end
    end

	
	local priority=-(self.layerNum-1)*20-4
    local btnScale=0.8
    local confirmBtnPos=ccp(self.bgSize.width/2,50)
    if colorLv<statueCfg.openStatue then
        local function goHandler() --跳转将领详情页面
            G_goToDialog2New("heroinfo",self.layerNum+1,false,nil,hid)
        end
        local upgradeHeroBtn=G_createBotton(self.bgLayer,ccp(self.bgSize.width/2-120,50),{getlocal("breakthrough"),G_getLS(25,20)},"BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",goHandler,btnScale,priority)
        confirmBtnPos=ccp(self.bgSize.width/2+120,50)
    end

    local function confirm()
        close()
    end
    local confirmBtn=G_createBotton(self.bgLayer,confirmBtnPos,{getlocal("confirm")},"BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",confirm,btnScale,priority)

    local function touchLuaSpr()
    end
    local touchDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function warStatueSmallDialog:initUpgradeBuffDialog(lastStatueVo,statueVo,layerNum,callback)
	self.isTouch=true
    self.isUseAmi=true
    self.layerNum=layerNum

    local dialogWidth,dialogHeight=560,170
    local buffDetailTb={}

    local sid=statueVo.sid
    local buffCfg,heroBuffCfg=statueCfg.skill[sid],statueCfg.arr1[sid]
    
    local lastBuffLv=warStatueVoApi:getWarStatueBuffLv(nil,lastStatueVo)
    local buffLv=warStatueVoApi:getWarStatueBuffLv(nil,statueVo)
    local lastBuff,curBuff=G_clone((buffCfg[lastBuffLv] or {})),G_clone((buffCfg[buffLv] or {}))
    if lastBuff.dmg and lastBuff.dmg>0 then
        lastBuff.dmage=lastBuff.dmg --攻击转换成伤害显示
        lastBuff.dmg=0
    end
    if curBuff.dmg and curBuff.dmg>0 then
        curBuff.dmage=curBuff.dmg --攻击转换成伤害显示
        curBuff.dmg=0
    end
    for hid,lv in pairs(lastStatueVo.hero) do
        local cfg=heroBuffCfg[hid][lv] or {0,0}
        lastBuff.dmg,lastBuff.maxhp=(lastBuff.dmg or 0)+cfg[1],(lastBuff.maxhp or 0)+cfg[2]
    end
    for hid,lv in pairs(statueVo.hero) do
        local cfg=heroBuffCfg[hid][lv] or {0,0}
        curBuff.dmg,curBuff.maxhp=(curBuff.dmg or 0)+cfg[1],(curBuff.maxhp or 0)+cfg[2]
    end
    local strWidth = 230
    for k,v in pairs(curBuff) do
        local lastValue=lastBuff[k] or 0
        if tonumber(lastValue)<tonumber(v) then
            local buffDescStr=warStatueVoApi:getBuffDesc(k,lastValue)
            local upgradeValueStr=warStatueVoApi:getBuffDesc(k,v,true)
            local descLb=GetTTFLabelWrap(buffDescStr,G_getLS(22,18),CCSizeMake(dialogWidth-strWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            local upgradeValueLb=GetTTFLabel(upgradeValueStr,G_getLS(22,18))

            local buffId=buffKeyMatchCodeCfg[k]
            local buffShowCfg=buffEffectCfg[buffId]
            local sortId=buffShowCfg.index
            buffDetailTb[sortId]={descLb,upgradeValueLb}

            dialogHeight=dialogHeight+descLb:getContentSize().height+20
        end
    end
    dialogHeight = dialogHeight + 30

    local function close()
        self:close()
        if callback then
            callback()
        end
    end
    if dialogWidth < 640 then
        dialogWidth = 640
    end
    if dialogHeight < 370 then
        dialogHeight = 370
    end

    self.bgSize=CCSizeMake(dialogWidth,dialogHeight)
    local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg27.png",CCRect(0,284,640,2),function ()end)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-100), getlocal("nbSkill_upgradeEffectStr"), G_getLS(36,24), 300, {anchorCcp=ccp(0.5, 0.5), lbType="center",lbTypeV="center", isBold=true})

    G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,-15), getlocal("ac_kxdllj_lb1"), G_getLS(22,18), 300, {anchorCcp=ccp(0.5, 1), lbType="center",lbTypeV="top", fColor=G_weakWarningColor})

    self:show()

    local posY=dialogBg:getContentSize().height - 170
	for k,v in pairs(buffDetailTb) do
        local descLb,upgradeValueLb=v[1],v[2]
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(G_getLS(90,50),posY)
        dialogBg:addChild(descLb)

        local upArrowSp=CCSprite:createWithSpriteFrameName("newUI_arrow5.png")
        upArrowSp:setAnchorPoint(ccp(0,0.5))
        upArrowSp:setPosition(ccp(dialogBg:getContentSize().width-200,descLb:getPositionY()-G_getH(descLb)/2))
        dialogBg:addChild(upArrowSp)

        upgradeValueLb:setAnchorPoint(ccp(0,0.5))
        upgradeValueLb:setPosition(dialogBg:getContentSize().width-120,upArrowSp:getPositionY())
        upgradeValueLb:setColor(ccc3(83,202,225))
        dialogBg:addChild(upgradeValueLb)

        posY=posY-descLb:getContentSize().height-20
    end

    local function touchLuaSpr()
        close()
    end
    local touchDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(230)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function warStatueSmallDialog:dispose()

end