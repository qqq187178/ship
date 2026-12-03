accessoryDecomposeDialog=smallDialog:new()

function accessoryDecomposeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=400
    self.dialogWidth=500

    self.parent=nil
    self.data=nil
    self.type=0     --是配件还是碎片
    return nc
end

function accessoryDecomposeDialog:init(layerNum,type,voData,parent)
	self.layerNum=layerNum
    self.parent=parent
    self.type=type
    self.data=voData

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    
    local sellMaterials,sellResource=accessoryVoApi:getSellItem(self.type,self.data)
    local mNum=0
    local keyTb={}
    local numTb={}
    for k,v in pairs(sellMaterials) do
        if(v>0)then
            mNum=mNum+1
            table.insert(keyTb,k)
            table.insert(numTb,v)
        end
    end
    if(sellResource>0)then
        mNum=mNum+1
        table.insert(numTb,sellResource)
    end


    local rowNum=math.floor((mNum-1)/2)+1
    if(rowNum==1)then
        self.dialogHeight=380
    elseif(rowNum==2)then
        self.dialogHeight=480
    else
        self.dialogHeight=580
    end
    local conH = self.dialogHeight-190
    local quality=self.data:getConfigData("quality")
    if quality>=3 then 
        self.dialogHeight=self.dialogHeight+50
        conH = self.dialogHeight-260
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
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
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
        elseif(quality==5)then
            titleStr=getlocal("accessory_redQuality")
        else
            titleStr=getlocal("accessory")
        end
    else
        titleStr=getlocal("elite_challenge_fragment_"..quality,{""})
    end
    local titleLb=GetTTFLabel(titleStr,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(size.width*0.5, size.height-titleLb:getContentSize().height/2-10)
    dialogBg:addChild(titleLb)

    local cellBg = G_addScale9Sp(self.bgLayer, ccp(10,140), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(size.width-20,conH), {anchorCcp=ccp(0,0), childNum=0} )
    local titleBgSp = G_addSp(cellBg, ccp(G_getW(cellBg)*0.5,G_getH(cellBg)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("accessory_sell_desc"), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})


    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    local tishiDesc=nil
    if quality>=3 then
        posX,posY=self.dialogWidth/2,self.dialogHeight-80
        tishiDesc=GetTTFLabelWrap(getlocal("promptBreakDown"),20,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tishiDesc:setAnchorPoint(ccp(0.5,0.5))
        tishiDesc:setPosition(ccp(posX,posY))
        dialogBg:addChild(tishiDesc)
        tishiDesc:setColor(ccc3(244,135,57))
    end
    if tishiDesc then
        posY=posY-tishiDesc:getContentSize().height-30
    else
        posX,posY=self.dialogWidth/2,self.dialogHeight-100
    end
    if quality<3 then
        posY = posY + 35
    end

    local sellDesc2=GetTTFLabelWrap(getlocal("accessory_sell_desc2"),20,CCSizeMake(self.dialogWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    sellDesc2:setAnchorPoint(ccp(0.5,1))
    sellDesc2:setPosition(ccp(posX,130))
    dialogBg:addChild(sellDesc2)
    sellDesc2:setColor(ccc3(168,168,168))

    posY = posY - 15
    for i=1,mNum do
        local iconName
        local mIcon
        local name
        if(i==mNum and sellResource>0)then
            iconName="resourse_normal_gold.png"
            name=getlocal("money")
        else
            iconName=accessoryCfg.propCfg[keyTb[i]].icon
            name=getlocal("accessory_smelt_"..keyTb[i])
        end
        if(keyTb[i]=="p8" or keyTb[i]=="p9" or keyTb[i]=="p10")then
            mIcon=GetBgIcon(iconName,nil,nil,80,80)
        else
            mIcon=CCSprite:createWithSpriteFrameName(iconName)
            mIcon:setScale(80/mIcon:getContentSize().width)
        end
        mIcon:setAnchorPoint(ccp(0,0))
        if(i%2~=0)then
            posX=20
            posY=posY-110
        else
            posX=dialogBg:getContentSize().width/2
        end
        mIcon:setPosition(posX,posY)
        dialogBg:addChild(mIcon)

        local nameLb=GetTTFLabelWrap(name,22,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(posX+90,posY+60))
        nameLb:setColor(ccc3(77,192,255))
        dialogBg:addChild(nameLb)
        local numLb=GetTTFLabel("x"..FormatNumber(numTb[i]),22)
        numLb:setAnchorPoint(ccp(0,0))
        numLb:setPosition(ccp(posX+90,posY))
        dialogBg:addChild(numLb)
    end

    local function onClickCancel()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local cancelItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickCancel,2,getlocal("cancel"),22)
    local cancelBtn=CCMenu:createWithItem(cancelItem);
    cancelBtn:setPosition(ccp(size.width-120,60))
    cancelBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancelBtn)

    local function onClickSell()
        PlayEffect(audioCfg.mouseClick)
        self:sell()
    end
    self.confirmItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClickSell,2,getlocal("confirm"),22)
    local confirmBtn=CCMenu:createWithItem(self.confirmItem);
    confirmBtn:setPosition(ccp(120,60))
    confirmBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(confirmBtn)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function accessoryDecomposeDialog:sell()
    local function callback(reward)
        local str=getlocal("accessory_sell_success")
        for k,v in pairs(reward) do
            local tmp
            if(k=="resource")then
                tmp=getlocal("money").." x"..FormatNumber(v)..","
            else
                tmp=getlocal("accessory_smelt_"..k).." x"..FormatNumber(v)..","
            end
            str=str..tmp
        end
        str=string.sub(str,1,string.len(str)-1)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
        if(self.parent~=nil)then
            self.parent:close()
        end
        self:close()
    end
    self.confirmItem:setEnabled(false)
    if(self.type==1)then
        accessoryVoApi:sellAccessory(1,self.data.id,callback)
    else
        accessoryVoApi:sellFragment(1,self.data.id,callback)
    end
end