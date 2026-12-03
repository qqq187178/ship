secondConfirmShowSmallDialog=smallDialog:new()

function secondConfirmShowSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function secondConfirmShowSmallDialog:showListProp(layerNum,istouch,isuseami,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback,desInfo,addStrTb,btn1,btn2,closeFlag,nocancel)
	local sd=secondConfirmShowSmallDialog:new()
    sd:initSecondConfirm(layerNum,istouch,isuseami,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback,desInfo,addStrTb,btn1,btn2,closeFlag,nocancel)
    return sd
end

function secondConfirmShowSmallDialog:initSecondConfirm(layerNum,istouch,isuseami,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback,desInfo,addStrTb,btn1,btn2,closeFlag,nocancel)
	self.isTouch=istouch
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    local nameFontSize=30


    base:removeFromNeedRefresh(self) --停止刷新

    self.dialogLayer=CCLayerColor:create(ccc4(0,0,0,180))
    self.dialogLayer:setTouchEnabled(true)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local jianGeH=30
    local btnH=100
    local bgSize=CCSizeMake(560,10+jianGeH*2+btnH)

    local desFontSize,desColor,alignmentX=25,G_ColorWhite,kCCTextAlignmentLeft
    if desInfo then
        desFontSize=desInfo[1] or 25
        desColor=desInfo[2] or G_ColorWhite
        alignmentX=desInfo[3] or kCCTextAlignmentLeft
    end
    local listDesLb, listDesLbHeight
    if type(contentDes) == "table" then
        listDesLb,listDesLbHeight=G_getRichTextLabel(contentDes[1],nil,desFontSize,bgSize.width-40,alignmentX,kCCVerticalTextAlignmentTop,nil,true)
    else
        listDesLb=GetTTFLabelWrap(contentDes,desFontSize,CCSizeMake(bgSize.width-40,0),alignmentX,kCCVerticalTextAlignmentTop)
        listDesLb:setColor(desColor)
        listDesLbHeight = listDesLb:getContentSize().height
    end

    local dialogBg2H=0
    bgSize.height=bgSize.height+dialogBg2H

    local addStrLbTb
    if addStrTb then
        dialogBg2H=listDesLbHeight+10
        addStrLbTb={}
        for k,strInfo in pairs(addStrTb) do
            local str=strInfo[1] or "" --文字
            local color=strInfo[2] or G_ColorWhite --颜色
            local fontSize=strInfo[3] or 25 --字号
            local alignmentX=strInfo[4] or kCCTextAlignmentLeft --水平对齐方式
            local space=strInfo[5] or 0 --与上面文字的间距
            local strLb=GetTTFLabelWrap(str,fontSize,CCSizeMake(bgSize.width-40,0),alignmentX,kCCVerticalTextAlignmentTop)
            strLb:setColor(color)
            if alignmentX==kCCTextAlignmentLeft then
                strLb:setAnchorPoint(ccp(0,0.5))
            elseif alignmentX==kCCTextAlignmentCenter then
                strLb:setAnchorPoint(ccp(0.5,0.5))
            end
            table.insert(addStrLbTb,strLb)
            dialogBg2H=dialogBg2H+strLb:getContentSize().height+space
        end
        dialogBg2H=dialogBg2H+10
    else
        dialogBg2H=listDesLbHeight+80
    end
    bgSize.height=bgSize.height+dialogBg2H

    local checkH=80
    if isCheck then
        bgSize.height=bgSize.height+checkH
    end
    if closeFlag==true then
        bgSize.height=bgSize.height+10
    end


    -- rewardItem
    local function touchHandler()
    end
    local dialogBg
    if closeFlag==true then
        local function close()
            self:close()
        end
        dialogBg=G_getNewDialogBg(bgSize,titleStr,nameFontSize,nil,self.layerNum,true,close)
    else
        dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHandler)
    end
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setContentSize(bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)


    -- 标题
    if closeFlag==nil or closeFlag==false then
        local nameLb=GetTTFLabelWrap(titleStr,nameFontSize,CCSizeMake(320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,0.5))
        nameLb:setColor(G_ColorYellowPro)
        nameLb:setPosition(bgSize.width/2,bgSize.height-40)
        self.bgLayer:addChild(nameLb)
    end

    local dialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    dialogBg2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-6,dialogBg2H))
    dialogBg2:setAnchorPoint(ccp(0.5,1))
    if closeFlag==true then
        dialogBg2:setPosition(self.bgLayer:getContentSize().width/2,bgSize.height-70)
    else
        dialogBg2:setPosition(self.bgLayer:getContentSize().width/2,bgSize.height-60)
    end
    self.bgLayer:addChild(dialogBg2)

    dialogBg2:addChild(listDesLb)

    local desPosX,desPosY,anchor=20,dialogBg2H/2 + listDesLbHeight/2,ccp(0,1)
    if alignmentX==kCCTextAlignmentLeft then
        desPosX=20
    elseif alignmentX==kCCTextAlignmentCenter then
        desPosX=dialogBg2:getContentSize().width/2
        anchor=ccp(0.5,1)
    end

    if addStrLbTb then
        desPosY=dialogBg2:getContentSize().height-listDesLbHeight/2-10
        local posX,posY=20,desPosY-listDesLbHeight/2
        for k,strLb in pairs(addStrLbTb) do
            local strInfo=addStrTb[k]
            local alignmentX=strInfo[4] or kCCTextAlignmentLeft --水平对齐方式
            local space=strInfo[5] or 0 --与上面文字的间距
            posY=posY-strLb:getContentSize().height/2-space
            if alignmentX==kCCTextAlignmentLeft then
                posX=10
            elseif alignmentX==kCCTextAlignmentCenter then
                posX=dialogBg2:getContentSize().width/2
            end
            strLb:setPosition(posX,posY)
            posY=posY-strLb:getContentSize().height/2
            dialogBg2:addChild(strLb)
        end
    end
    listDesLb:setAnchorPoint(anchor)
    listDesLb:setPosition(desPosX,desPosY)

    local selectSp
    local unSelectSp
    if isCheck then
        local selectSpPosY=10+btnH+checkH/2-10
        local function touch()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            PlayEffect(audioCfg.mouseClick)
            local visibleFlag=selectSp:isVisible()
            print("visibleFlag",visibleFlag)
            selectSp:setVisible(not visibleFlag)
        end
        local selectBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        selectBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,checkH))
        selectBg:setPosition(self.bgLayer:getContentSize().width/2,selectSpPosY)
        self.bgLayer:addChild(selectBg)
        selectBg:setTouchPriority(-(self.layerNum-1)*20-4)
        selectBg:setOpacity(0)

        local picstr1, picstr2 = "LegionCheckBtn.png", "LegionCheckBtnUn.png"
        if closeFlag==true then
            picstr1, picstr2 = "newUI_select1.png", "newUI_select2.png"
        end
        
        selectSp=LuaCCSprite:createWithSpriteFrameName(picstr1,function() end)
        selectBg:addChild(selectSp,2)
        selectSp:setAnchorPoint(ccp(0,0.5))
        selectSp:setPosition(140,selectBg:getContentSize().height/2)
        selectSp:setVisible(false)

        unSelectSp=CCSprite:createWithSpriteFrameName(picstr2)
        selectBg:addChild(unSelectSp)
        unSelectSp:setAnchorPoint(ccp(0,0.5))
        unSelectSp:setPosition(140,selectBg:getContentSize().height/2)

        local todayLb=GetTTFLabelWrap(getlocal("alienWeapon_not_prompt_day"),25,CCSizeMake(selectBg:getContentSize().width-200-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        todayLb:setPosition(200,selectBg:getContentSize().height/2)
        todayLb:setAnchorPoint(ccp(0,0.5))
        selectBg:addChild(todayLb)
    end


    local scale=0.8
    if closeFlag==true then
        scale = 1
    end
    local function touchOKFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if callback1 then
            callback1()
        end
        if isCheck then
            local visibleFlag=selectSp:isVisible()
            local flag=0
            if visibleFlag==true then
                flag=1
            else
                flag=0
            end
            if callback2 then
                callback2(flag)
            end
        end
        
        self:close()
    end
    local btnStr=getlocal("confirm")
    if btn1 then
        btnStr=btn1[1]
    end

    local okMenuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touchOKFunc,2,btnStr,G_getLS(22,18)/scale)
    okMenuItem:setAnchorPoint(ccp(0.5,0.5))
    okMenuItem:setScale(scale)
    local okMenuBtn=CCMenu:createWithItem(okMenuItem)
    if nocancel then
        okMenuBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,60))
    else
        okMenuBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2+140,60))
    end
    okMenuBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(okMenuBtn,2)

    if not nocancel then
        local function touchCancelFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            PlayEffect(audioCfg.mouseClick)
            if cancelCallback then
                cancelCallback()
            end
            self:close()
        end
        btnStr=getlocal("cancel")
        if btn2 then
            btnStr=btn2[1]
        end
        local cancelMenuItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",touchCancelFunc,2,btnStr,25/scale)
        cancelMenuItem:setAnchorPoint(ccp(0.5,0.5))
        cancelMenuItem:setScale(scale)
        local cancelMenuBtn=CCMenu:createWithItem(cancelMenuItem)
        cancelMenuBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2-140,60))
        cancelMenuBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(cancelMenuBtn,2)
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer

end