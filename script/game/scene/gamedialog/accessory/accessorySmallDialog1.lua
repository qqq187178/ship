accessorySmallDialog=smallDialog:new()

function accessorySmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=550
    self.dialogWidth=550

    self.parent=nil
    self.data=nil
    self.type=0     --是配件还是碎片
    require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialog"
    require "luascript/script/game/scene/gamedialog/accessory/accessoryDecomposeDialog"
    return nc
end

function accessorySmallDialog:init(layerNum,aVo,fVo,parent,tankID,partID,canSell)
	self.layerNum=layerNum
    self.parent=parent
    if(aVo~=nil)then
        self.data=aVo
        self.type=1
    elseif(fVo~=nil)then
        self.data=fVo
        self.type=2
    end
    self.tankID=tankID
    self.partID=partID
    self.canSell=canSell

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168,86,10,10),nilFunc)
    self.dialogLayer=CCLayer:create()
    
    if(self.type==2)then
        if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
            self.dialogHeight=450
        else
            self.dialogHeight=500
        end
    end
    local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleStr
    local quality=self.data:getConfigData("quality")
    if(self.type==1)then
        if(quality==1)then
            titleStr=getlocal("accessory_greenQuality")
        elseif(quality==2)then
            titleStr=getlocal("accessory_blueQuality")
        elseif(quality==3)then
            titleStr=getlocal("accessory_purpleQuality")
        elseif(quality==4)then
            titleStr=getlocal("accessory_orangeQuality")
        else
            titleStr=getlocal("accessory")
        end
    else
        titleStr=getlocal("elite_challenge_fragment_"..quality,{""})
    end
    local titleLb=GetTTFLabel(titleStr,36)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    local icon
    if(self.type==1)then
        icon=accessoryVoApi:getAccessoryIcon(self.data.type,60,80,nil)
    else
        icon=accessoryVoApi:getFragmentIcon(self.data.id,60,80,nil)
    end
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(50,self.dialogHeight-200)
    dialogBg:addChild(icon)

    local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),25,CCSizeMake(icon:getContentSize().width+75,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0.5,1))
    local posX,posY=icon:getPosition()
    nameLb:setPosition(posX+icon:getContentSize().width/2,posY-5)
    dialogBg:addChild(nameLb)

    local leftMaxPos=posY-nameLb:getContentSize().height

    if(self.type==2)then
        local numLb=GetTTFLabel(self.data.num.."/"..self.data:getConfigData("composeNum"),25)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(posX+icon:getContentSize().width/2,posY-5-nameLb:getContentSize().height)
        dialogBg:addChild(numLb)
        leftMaxPos=leftMaxPos-numLb:getContentSize().height
    end

    posX,posY=200,self.dialogHeight-140
    local rank
    if(self.data.rank==nil)then
        rank=0
    else
        rank=self.data.rank
    end
    self.rankLb=GetTTFLabel(getlocal("accessory_rank",{rank}),25)
    self.rankLb:setAnchorPoint(ccp(0,0))
    self.rankLb:setPosition(posX,posY)
    dialogBg:addChild(self.rankLb)

    posY=posY-35
    local lv
    if(self.data.lv==nil)then
        lv=0
    else
        lv=self.data.lv
    end
    self.lvLb=GetTTFLabel(getlocal("accessory_lv",{lv}),25)
    self.lvLb:setAnchorPoint(ccp(0,0))
    self.lvLb:setPosition(posX,posY)
    dialogBg:addChild(self.lvLb)

    local tmpVo
    if(self.type==1)then
        tmpVo=aVo
    else
        require "luascript/script/game/gamemodel/accessory/accessoryVo"
        tmpVo=accessoryVo:new()
        tmpVo:initWithData({id=0,type=self.data:getConfigData("output"),lv=0,rank=0})
    end
    local attTb=tmpVo:getAtt()
    local attTypeTb=tmpVo:getConfigData("attType")
    local attEffectTb=accessoryCfg.attEffect
    self.attLbs={}
    for k,v in pairs(attTypeTb) do
        posY=posY-35
        local effectStr
        if(attEffectTb[tonumber(v)]==1)then
            effectStr=string.format("%.2f",attTb[k]).."%%"
        else
            effectStr=attTb[k]
        end
        local attLb=GetTTFLabel(getlocal("accessory_attAdd_"..v,{effectStr}),25)
        attLb:setAnchorPoint(ccp(0,0))
        attLb:setPosition(posX,posY)
        dialogBg:addChild(attLb)
        self.attLbs[k]=attLb
    end

    if(self.type==1)then
        posY=posY-12
        self.gsLb=GetTTFLabelWrap(getlocal("accessory_gsAdd",{self.data:getGS()}),28,CCSizeMake(dialogBg:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        self.gsLb:setColor(G_ColorGreen)
        self.gsLb:setAnchorPoint(ccp(0,1))
        self.gsLb:setPosition(posX,posY)
        dialogBg:addChild(self.gsLb)
    end

    if(leftMaxPos<posY)then
        posY=leftMaxPos
    end

    local tankStr
    local tankID
    local btnHeight
    local localStr
    if(self.type==1)then
        tankID=self.data:getConfigData("tankID")
        btnHeight=175
        localStr="accessory_fit_part"
    else
        local output=self.data:getConfigData("output")
        if(output~="")then
            local aCfg=accessoryCfg.aCfg[output]
            if(aCfg~=nil)then
                tankID=aCfg.tankID
            else
                tankID=1
            end
        end
        btnHeight=120
        localStr="accessory_fragment_fit_part"
    end
    if(tankID==1)then
        tankStr=getlocal("tanke")
    elseif(tankID==2)then
        tankStr=getlocal("jianjiche")
    elseif(tankID==3)then
        tankStr=getlocal("zixinghuopao")
    elseif(tankID==4)then
        tankStr=getlocal("huojianche")
    end
    local tankLb=GetTTFLabelWrap(getlocal(localStr,{tankStr}),25,CCSizeMake(self.dialogWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)        
    tankLb:setAnchorPoint(ccp(0.5,0.5))

    tankLb:setPosition(dialogBg:getContentSize().width/2,(posY-btnHeight)/2+btnHeight-30)
    dialogBg:addChild(tankLb)
    
    local btnSize=25
    if G_getCurChoseLanguage()=="ru" then
        btnSize=20
    end
    local function onClickSell()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:sell()
    end

    local sellItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickSell,2,getlocal("decompose"),btnSize,38)
    local sellBtn=CCMenu:createWithItem(sellItem);
    if(self.type==2)then
        sellBtn:setPosition(ccp(size.width-120,60))
    else
        sellBtn:setPosition(ccp(size.width-120,140))
    end
    sellBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(sellBtn)

    if(self.canSell~=1)then
        sellItem:setEnabled(false)
        local function onClickMask()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_onlybagcansell"),28)
        end
        

        local function onClickMask2()
            if self.canSell==2 then
                do return end
            end

            PlayEffect(audioCfg.mouseClick)
            self:close()
            activityAndNoteDialog:closeAllDialog()
            require "luascript/script/game/scene/gamedialog/purifying/purifyingDialog1"
            local td=purifyingDialog1:new()
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("purifying"),true,self.layerNum+1)
            sceneGame:addChild(dialog,4)
        end
        local callback=onClickMask
        local sellStr=getlocal("decompose")
        if accessoryVoApi:succinctIsOpen() and self.data:getConfigData("quality")>2 then
            sellItem:setEnabled(true)
            sellStr = getlocal("purifying")
            callback=onClickMask2
            local lb = tolua.cast(sellItem:getChildByTag(38),"CCLabelTTF")
            lb:setString(getlocal("purifying"))


        end

        local sellMaskItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callback,2,sellStr,btnSize)
        sellMaskItem:setOpacity(0)
        local sellMaskBtn=CCMenu:createWithItem(sellMaskItem)
        sellMaskBtn:setPosition(sellBtn:getPosition())
        sellMaskBtn:setTouchPriority(-(layerNum-1)*20-3)
        dialogBg:addChild(sellMaskBtn)
        if self.canSell==2 then
            sellItem:setEnabled(false)

        end
    end

    local function onClickLeftBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if(self.type==1)then
            self:ware()
        else
            self:compose()
        end
    end
    local btnStr
    local showBtnFlag=false
    if(self.type==1)then
        if(self.tankID~=nil)then
            btnStr=getlocal("accessory_unware")
        else
            btnStr=getlocal("accessory_ware")
        end
        local tankID="t"..self.data:getConfigData("tankID")
        local partID="p"..self.data:getConfigData("part")
        if(accessoryVoApi.equip[tankID]==nil or accessoryVoApi.equip[tankID][partID]==nil)then
            showBtnFlag=true
        end
    else
        local composeNum=tonumber(self.data:getConfigData("composeNum"))
        if(self.data.num>=composeNum)then
            showBtnFlag=true
            btnStr=getlocal("compose")
        else
            local multiNum=accessoryVoApi:getMultiFragmentNum()
            if(self.data.num+multiNum>=composeNum)then
                btnStr=getlocal("compose")
            else
                btnStr=getlocal("accessory_get")
            end
        end
    end
    local leftItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickLeftBtn,2,btnStr,btnSize)
    if(showBtnFlag)then
        local capInSet1 = CCRect(17, 17, 1, 1)
        local function touchClick()
        end
        local wareIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
        wareIcon:setScale(0.5)
        wareIcon:setPosition(ccp(140,55))
        leftItem:addChild(wareIcon)
    end
    local leftBtn=CCMenu:createWithItem(leftItem);
    if(self.type==2)then
        leftBtn:setPosition(ccp(120,60))
    else
        leftBtn:setPosition(ccp(120,140))
    end
    leftBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(leftBtn)

    if(self.type==1)then
        local function onClickUpgrade()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showEquipDialog(0)
        end
        local upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickUpgrade,2,getlocal("upgrade"),btnSize)
        local upgradeBtn=CCMenu:createWithItem(upgradeItem)
        upgradeBtn:setPosition(ccp(120,60))
        upgradeBtn:setTouchPriority(-(layerNum-1)*20-2);
        dialogBg:addChild(upgradeBtn)
        local function onClickSmelt()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showEquipDialog(1)
        end

        local smeltItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickSmelt,2,getlocal("smelt"),btnSize)
        local smeltBtn=CCMenu:createWithItem(smeltItem)
        smeltBtn:setPosition(ccp(size.width-120,60))
        smeltBtn:setTouchPriority(-(layerNum-1)*20-2);
        dialogBg:addChild(smeltBtn)
    end
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    local function onRefresh(event,data)
        for k,v in pairs(data.type) do
            if(v==1 or v==2)then
                self:refresh()
                break
            end
        end
    end
    self.refreshListener=onRefresh
    eventDispatcher:addEventListener("accessory.data.refresh",self.refreshListener)
end

function accessorySmallDialog:sell()
    local smallDialog=accessoryDecomposeDialog:new()
    smallDialog:init(self.layerNum+1,self.type,self.data,self)
end

function accessorySmallDialog:ware()
    if(self.tankID~=nil)then
        local leftGrid=accessoryVoApi:getABagLeftGrid()
        if(leftGrid==nil or leftGrid<=0)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),28)
            do return end
        end
        local function callback()
            if(self.parent~=nil)then
                self.parent:refresh()
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_takeoff_success"),28)
            self:close()
        end
        accessoryVoApi:takeOff(self.tankID,self.partID,callback)
    else
        if(accessoryVoApi:checkCanWare(self.data)==false)then
            local unlockLv=accessoryCfg.partUnlockLv[tonumber(self.data:getConfigData("part"))]
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_part_unlock_desc",{unlockLv}),30)
            do return end 
        end
        local function callback(data)
            if(self.parent~=nil)then
                self.parent:refresh()
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_ware_success"),28)
            self:close()
            -- if(data.oldfc and data.newfc)then
            --     local oldpower=tonumber(data.oldfc)
            --     local newpower=tonumber(data.newfc)
            --     local function onShowPowerChange()
            --         smallDialog:showPowerChangeEffect(oldpower,newpower)
            --     end
            --     local callFunc=CCCallFunc:create(onShowPowerChange)
            --     local delay=CCDelayTime:create(0.5)
            --     local acArr=CCArray:create()
            --     acArr:addObject(delay)
            --     acArr:addObject(callFunc)
            --     local seq=CCSequence:create(acArr)
            --     sceneGame:runAction(seq)
            -- end
        end
        if(self.type==1 and self.data~=nil)then
            accessoryVoApi:ware(self.data.id,callback)
        end
    end
end

function accessorySmallDialog:compose()
    local needNum=tonumber(self.data:getConfigData("composeNum"))
    local leftGrid=accessoryVoApi:getABagLeftGrid()
    local function callback()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
        if(self.parent~=nil)then
            self.parent:refresh()
        end
        self:close()
    end
    if(self.data.num<needNum)then
        local multiNum=accessoryVoApi:getMultiFragmentNum()
        if(self.data.num+multiNum<needNum)then
            -- self.parent.parent:tabClick(1)
            if(playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
            else
                -- 这里第二个参数为true，则补给线页面不重新加载配件的plist
                accessoryVoApi:showSupplyDialog(self.layerNum+1,true)
            end
            self:close()
            do return end
        else
            if(leftGrid==nil or leftGrid<=0)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),30)
                do return end
            end
            local function onConfirm()
                accessoryVoApi:compose(self.data.id,true,callback)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("accessory_use_multiFragment"),nil,self.layerNum+1)
        end
    else
        if(leftGrid==nil or leftGrid<=0)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),30)
            do return end
        end
        accessoryVoApi:compose(self.data.id,false,callback)
    end
end

function accessorySmallDialog:showEquipDialog(tab)
    local td=accessoryEquipDialog:new(self.data,self.tankID,self.partID,self)
    local title=getlocal("accessory")
    local tbArr={getlocal("upgrade"),getlocal("smelt")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,title,true,self.layerNum+1)
    sceneGame:addChild(dialog,self.layerNum+1)
    td:tabClick(tab)
end

function accessorySmallDialog:refresh()
    self.rankLb:setString(getlocal("accessory_rank",{self.data.rank}))
    self.lvLb:setString(getlocal("accessory_lv",{self.data.lv}))
    local tmpVo
    if(self.type==1)then
        tmpVo=self.data
    else
        require "luascript/script/game/gamemodel/accessory/accessoryVo"
        tmpVo=accessoryVo:new()
        tmpVo:initWithData({id=0,type=self.data:getConfigData("output"),lv=0,rank=0})
    end
    local attTb=tmpVo:getAtt()
    local attTypeTb=tmpVo:getConfigData("attType")
    local attEffectTb=accessoryCfg.attEffect
    for k,v in pairs(attTypeTb) do
        local effectStr
        if(attEffectTb[tonumber(v)]==1)then
            effectStr=string.format("%.2f",attTb[k]).."%%"
        else
            effectStr=attTb[k]
        end
        self.attLbs[k]:setString(getlocal("accessory_attAdd_"..v,{effectStr}))
    end

    if(self.type==1)then
        self.gsLb:setString(getlocal("accessory_gsAdd",{self.data:getGS()}))
    end
end

function accessorySmallDialog:dispose()
    eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
end