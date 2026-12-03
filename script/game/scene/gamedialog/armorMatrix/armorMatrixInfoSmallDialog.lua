armorMatrixInfoSmallDialog=smallDialog:new()

function armorMatrixInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    return nc
end

-- 传id  或者 （rewardMid,level） 其中一个就行
-- rewardMid,level  前台奖励格式不知道id 传 rewardMid,level
function armorMatrixInfoSmallDialog:init(id,layerNum,isShowBtn,rewardMid,level)
    self.layerNum=layerNum

    local tankPos,index=armorMatrixVoApi:getEquipedPos(id)
    local mid,lv
    if id then
        mid,lv=armorMatrixVoApi:getMidAndLevelById(id)
    else
        mid=rewardMid
        lv=level
    end
    

    local cfg=armorMatrixVoApi:getCfgByMid(mid)
    if tankPos==nil or index==nil then
        isShowBtn=false
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,320
    if isShowBtn==true then
        bgWidth,bgHeight=550,380
    end
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()
    
    if isShowBtn==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
        local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
        closeBtnItem:setPosition(ccp(0,0))
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10))
        self.bgLayer:addChild(self.closeBtn,2)
    end


    local posy=self.bgLayer:getContentSize().height-23
    local titleLb = GetTTFLabel(getlocal(cfg.name),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,posy))
    self.bgLayer:addChild(titleLb,1)
    local color=armorMatrixVoApi:getColorByQuality(cfg.quality)
    titleLb:setColor(color)

    posy=posy-40
    local function nilFunc()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(bgWidth-20,bgHeight-180))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(10,110))

    posy=posy-80
    -- local iconSp=CCSprite:createWithSpriteFrameName("pro_ship_attack.png")
    local function clickHandler( ... )
    end
    local iconSp=armorMatrixVoApi:getArmorMatrixIcon(mid,100,100,clickHandler,lv)
    -- iconSp:setScale(150/iconSp:getContentSize().width)
    iconSp:setPosition(ccp(100,posy))
    self.bgLayer:addChild(iconSp,1)
    local bg=tolua.cast(iconSp:getChildByTag(2002),"CCSprite")
    local lb=tolua.cast(iconSp:getChildByTag(2001),"CCLabelTTF")
    local lbScale=0.8
    if bg then
        bg:setScaleX((lb:getContentSize().width*lbScale+30)/bg:getContentSize().width)
        bg:setScaleY((lb:getContentSize().height*lbScale+5)/bg:getContentSize().height)
        bg:setPositionY(bg:getPositionY()-2)
    end
    if lb then
        lb:setScale(lbScale)
    end
    

    local attrStr,value=armorMatrixVoApi:getAttrAndValue(mid,lv)
    local attrLb=GetTTFLabel(attrStr,G_t5)
    attrLb:setAnchorPoint(ccp(0,0.5))
    attrLb:setPosition(ccp(140+50,posy+65-30))
    self.bgLayer:addChild(attrLb,1)
    local valueLb=GetTTFLabel("+"..value.."%",G_t13)
    valueLb:setAnchorPoint(ccp(0,0.5))
    valueLb:setPosition(ccp(attrLb:getPositionX()+attrLb:getContentSize().width+10,posy+65-30))
    self.bgLayer:addChild(valueLb,1)
    valueLb:setColor(G_ColorYellowPro)

    local descStr=armorMatrixVoApi:getDescByMid(mid)
    local descLb=GetTTFLabelWrap(descStr,G_t6,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(140+50,posy-45))
    self.bgLayer:addChild(descLb,1)


    if isShowBtn==true then
        local posy=60
        local btnScale=0.9
        --卸下按钮
        local function onRemove()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local isFull=armorMatrixVoApi:bagIsOver(1)
            if isFull==true then
                local function onConfirm()
                    self:close()
                    armorMatrixVoApi:showBagDialog(self.layerNum)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("armorMatrix_bag_full"),nil,self.layerNum+1)
                do return end
            end

            local function armorRemoveCallback( ... )
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_takeoff_success"),30)
            end
            local mid=armorMatrixVoApi:getEquipedData(tankPos,index)
            if mid then
                local cfg=armorMatrixVoApi:getCfgByMid(mid)
                if cfg and cfg.part then
                    local line,id,pos=tankPos,nil,cfg.part
                    armorMatrixVoApi:armorUsedAndRemove(line,id,pos,armorRemoveCallback)
                end
            end
            self:close()
        end
        local removeItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onRemove,nil,getlocal("accessory_unware"),22)
        removeItem:setScale(btnScale)
        local removeMenu=CCMenu:createWithItem(removeItem)
        removeMenu:setTouchPriority(-(layerNum-1)*20-4)
        removeMenu:setAnchorPoint(ccp(0.5,0.5))
        removeMenu:setPosition(ccp(100,posy))
        self.bgLayer:addChild(removeMenu,1)
        
        --更换按钮
        local function onChange()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            armorMatrixVoApi:showSelectDialog(tankPos,index,layerNum)
            self:close()
        end
        local changeItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onChange,nil,getlocal("armorMatrix_change"),22)
        changeItem:setScale(btnScale)
        local changeMenu=CCMenu:createWithItem(changeItem)
        changeMenu:setTouchPriority(-(layerNum-1)*20-4)
        changeMenu:setAnchorPoint(ccp(0.5,0.5))
        changeMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,posy))
        self.bgLayer:addChild(changeMenu,1)
        if tankPos and index then
            local armors=armorMatrixVoApi:hasBetterTb(tankPos)
            if armors and armors[index] and armors[index]==1 then
                local newsTip=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function ()end)
                newsTip:setScale(0.8)
                newsTip:setPosition(ccp(changeItem:getContentSize().width-15,changeItem:getContentSize().height-15))
                changeItem:addChild(newsTip,9)
            end
        end

        --升级按钮
        local function onUpgrade()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local upgradeLevel,_,_=armorMatrixVoApi:canUpgradeMaxlevel(id)
            if not upgradeLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_upgrade_max"),30)
                return
            end
            armorMatrixVoApi:showUpgradeSmallDialog(id,tankPos,layerNum+1,isShowBtn)
            self:close()
        end
        local upgradeItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onUpgrade,nil,getlocal("upgradeBuild"),22)
        upgradeItem:setScale(btnScale)
        local upgradeMenu=CCMenu:createWithItem(upgradeItem)
        upgradeMenu:setTouchPriority(-(layerNum-1)*20-4)
        upgradeMenu:setAnchorPoint(ccp(0.5,0.5))
        upgradeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-100,posy))
        self.bgLayer:addChild(upgradeMenu,1)
    end


    local function touchLuaSpr()
        if isShowBtn==true then
        else
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

