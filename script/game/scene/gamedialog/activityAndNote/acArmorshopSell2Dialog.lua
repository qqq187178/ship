acArmorshopSell2Dialog=smallDialog:new()
function acArmorshopSell2Dialog:new()
    local nc={
            container,
            touchDialogBg,
            isUseAmi,
            id,
          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end



function acArmorshopSell2Dialog:init(callBack,price2,costNum,halfNum,addDes,item,layerNum,hideNum)
    --self.bgLayer=CCLayer:create()
    local strSize2 = 20
    local diaHeighT = 550
    local tip1Height = 20
    local tip2Height = 60
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
        diaHeighT= 450
        tip1Height = 0
        tip2Height = 30
    end
    local function touchDialog()
        -- PlayEffect(audioCfg.mouseClick)
        -- self:close()
    end
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    dialogBg:setContentSize(CCSizeMake(550,diaHeighT))
    self.bgLayer=dialogBg
    self.dialogLayer:addChild(self.bgLayer,1)
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:addChild(self.touchDialogBg)
    
    local dialogBgHeight =dialogBg:getContentSize().height-20
    local dialogBgWidth  =dialogBg:getContentSize().width-5

    if addDes then
        local daibiTip=GetTTFLabelWrap(addDes,20,CCSizeMake(dialogBgWidth-20,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        daibiTip:setPosition(ccp(dialogBgWidth*0.5,dialogBgHeight*0.5-tip1Height-35))
        daibiTip:setAnchorPoint(ccp(0.5,0.5));
        self.bgLayer:addChild(daibiTip,2)
        daibiTip:setColor(G_ColorOrange)
    end

--取消----------------
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         
         self:close()
    end
    local cancleItem =GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",cancleHandler,2)
    
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleItem:setAnchorPoint(ccp(1,1))
    cancleItem:setScale(0.9)
    cancleMenu:setPosition(ccp(dialogBg:getContentSize().width-5,dialogBg:getContentSize().height-10))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if playerVoApi:getGems()<halfNum then
            GemsNotEnoughDialog(nil,nil,halfNum-playerVoApi:getGems(),layerNum+1,halfNum,nil)
            do return end
        end
        callBack(false)
        self:close()
    end
    local leftStr=getlocal("buy")
    
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,leftStr,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBgWidth*0.25,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    self.bgLayer:addChild(sureMenu)
    
    local needPosY = sureItem:getContentSize().height
-------------
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(0.8)
    goldIcon:setAnchorPoint(ccp(1,0))
    goldIcon:setPosition(ccp(sureItem:getContentSize().width*0.5-5,needPosY))
    sureItem:addChild(goldIcon,1)

    -- local costStr=GetTTFLabelWrap(tonumber(costNum),28,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    local costStr= GetTTFLabel(tonumber(costNum),24)
    costStr:setPosition(ccp(goldIcon:getPositionX()-goldIcon:getContentSize().width+5,needPosY))
    costStr:setAnchorPoint(ccp(1,0));
    sureItem:addChild(costStr,2)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setAnchorPoint(ccp(1,0))
    rline:setPosition(ccp(goldIcon:getPositionX()-goldIcon:getContentSize().width+5,needPosY+10))
    sureItem:addChild(rline,1)

    -- local halfStr=GetTTFLabelWrap(tonumber(halfNum),28,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    local halfStr = GetTTFLabel(tonumber(halfNum),28)
    halfStr:setPosition(ccp(sureItem:getContentSize().width*0.5,needPosY))
    halfStr:setAnchorPoint(ccp(0,0));
    sureItem:addChild(halfStr,2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0))
    goldIcon2:setPosition(ccp(halfStr:getPositionX()+halfStr:getContentSize().width,needPosY))
    sureItem:addChild(goldIcon2,1)

    if price2 then
        local function sureHandler2()
            PlayEffect(audioCfg.mouseClick)
            if playerVoApi:getGems()<price2 then
                GemsNotEnoughDialog(nil,nil,price2-playerVoApi:getGems(),layerNum+1,price2,nil)
                do return end
            end
            callBack(true)
            self:close()
        end
        local leftStr2=getlocal("ac_armorshop_tab2_lb5")
        local sureItem2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler2,2,leftStr2,25)
        local sureMenu2=CCMenu:createWithItem(sureItem2);
        sureMenu2:setPosition(ccp(dialogBgWidth*0.75,60))
        sureMenu2:setTouchPriority(-(layerNum-1)*20-2);
        self.bgLayer:addChild(sureMenu2)

        local halfStr_2 = GetTTFLabel(tonumber(price2),28)
        halfStr_2:setPosition(ccp(sureItem2:getContentSize().width*0.5-5,needPosY))
        halfStr_2:setAnchorPoint(ccp(0.5,0));
        sureItem2:addChild(halfStr_2,2)

        local goldIcon2_2 = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon2_2:setAnchorPoint(ccp(0,0))
        goldIcon2_2:setPosition(ccp(halfStr_2:getPositionX()+halfStr_2:getContentSize().width*0.5,needPosY))
        sureItem2:addChild(goldIcon2_2,1)

        if price2<=0 then
            sureItem2:setEnabled(false)
            halfStr_2:setVisible(false)
            goldIcon2_2:setVisible(false)
        end
    end

    local function touch()  end
    local spriteIcon
    if item.type=="w" and item.eType and item.eType=="f" then
        spriteIcon=superWeaponVoApi:getFragmentIcon(item.key,touch)
    elseif item.type=="w" and item.eType and item.eType=="c" then
        spriteIcon=superWeaponVoApi:getCrystalIcon(item.key,touch)      
    elseif item.type=="h" then
        spriteIcon=heroVoApi:getHeroIcon(item.key,1,false,touch)
    elseif item.type=="p" and item.equipId then
        eType=string.sub(item.equipId,1,1)
        if eType=="a" then
            spriteIcon=accessoryVoApi:getAccessoryIcon(item.equipId,nil,100,touch)
        elseif eType=="f" then
            spriteIcon=accessoryVoApi:getFragmentIcon(item.equipId,nil,100,touch)
        else
            spriteIcon = item.pic--CCSprite:createWithSpriteFrameName(item.pic)
        end
    elseif item.type=="p" and propCfg[item.key] and propCfg[item.key].useGetHero then
        local heroData={h=G_clone(propCfg[item.key].useGetHero)}
        local hItmeTb=FormatItem(heroData)
        local hItme=hItmeTb[1]
        if hItme and hItme.type=="h" then
            if hItme.eType=="h" then
                local productOrder=hItme.num
                spriteIcon = heroVoApi:getHeroIcon(hItme.key,productOrder,true,touch)
            else
                spriteIcon = heroVoApi:getHeroIcon(hItme.key,1,false,touch)
            end
        end
    else
        spriteIcon = item.pic--CCSprite:createWithSpriteFrameName(item.pic)
    end
    spriteIcon:setAnchorPoint(ccp(0,0.5))
    -- if spriteIcon:getContentSize().width>100 then
    --    spriteIcon:setScale(100/150)
    -- end
    local spScale = 100/spriteIcon:getContentSize().width
    spriteIcon:setScale(spScale)
    spriteIcon:setPosition(30,dialogBgHeight-100)
    self.bgLayer:addChild(spriteIcon,2)
    
    local spPosyAndLength = spriteIcon:getPositionX()+spriteIcon:getContentSize().width*spScale
    if item.num then
        local picNumsStr = GetTTFLabel("x"..item.num,22)
        local thiPos = ccp(spPosyAndLength-5,spriteIcon:getPositionY()-45)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(thiPos)
        self.bgLayer:addChild(picNumsStr,3)

        local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
        strBg:setAnchorPoint(ccp(1,0))
        strBg:setOpacity(150)
        strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
        strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
        strBg:setPosition(thiPos)
        self.bgLayer:addChild(strBg,2)
    end


    local nameStr=item.name
    if item and item.type and item.type=="c" then
      nameStr=getlocal(item.name,{item.num})
    end
    
    local lbName=GetTTFLabelWrap(nameStr,28,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbName:setPosition(ccp(spriteIcon:getContentSize().width+5,spriteIcon:getContentSize().height))
    lbName:setAnchorPoint(ccp(0,1));
    spriteIcon:addChild(lbName,2)
    lbName:setColor(G_ColorYellowPro)
    
    -- local lbNum=GetTTFLabel(getlocal("propInfoNum",{item.num}),25)
    local lbNum = nil
    if item.type == "c" then
      lbNum=GetTTFLabel(getlocal("buffLv",{item.num}),25)
    else
      lbNum=GetTTFLabel(getlocal("propInfoNum",{item.num}),25)
    end
    lbNum:setPosition(140,dialogBgHeight-100)
    lbNum:setAnchorPoint(ccp(0,0.5));
    -- self.bgLayer:addChild(lbNum,2)
    if hideNum == true then
      lbNum:setVisible(false)
    end

    local labelSize = CCSize(350, 0);
    local desc=""
    if (item.eType=="c" and item.type=="w") or (item.type=="aw" and item.key=="exp") then
      desc=item.desc
    else
      desc=getlocal(item.desc)
    end

    if (item and item.type=="w" and item.eType=="f") then
        desc=item.desc
    elseif item and item.type and item.type=="c" then
        local techCfg=checkPointVoApi:getChallengeTechCfg()
        if techCfg and item.key and techCfg[item.key] and techCfg[item.key].value then
            local valueTb=techCfg[item.key].value
            if valueTb and valueTb[item.num] then
                local percent=(valueTb[item.num]*100).."%%"
                desc=getlocal(item.desc,{percent})
            end
        end
    end

    if item.type=="h" then
        if heroListCfg and item.id and heroListCfg["h"..item.id] and item.desc=="hero_virtual_desc" then
            local cfg=heroListCfg["h"..item.id]
            local name = getlocal(cfg.heroName)
            if cfg and cfg.fusion and cfg.fusion.soul and cfg.fusionId and cfg.fusion.soul[cfg.fusionId] then
                local num = cfg.fusion.soul[cfg.fusionId]
                desc=getlocal(item.desc,{num,name})
            end
        end
    end
    local lbDescription=GetTTFLabelWrap(desc,strSize2,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(ccp(spriteIcon:getContentSize().width+15,spriteIcon:getContentSize().height-lbName:getContentSize().height-5*(1/spScale)-10))
    lbDescription:setAnchorPoint(ccp(0,1));
    spriteIcon:addChild(lbDescription,2)

    lbName:setScale(1/spScale)
    lbDescription:setScale(1/spScale)


    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.dialogLayer,layerNum+1)
    self:show()

end