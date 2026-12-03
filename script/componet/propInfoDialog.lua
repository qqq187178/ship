propInfoDialog={}
function propInfoDialog:new()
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
--container:父容器 item:物品信息  hideNum 是否隐藏数量显示 isOwn 数量是否显示成拥有数量
function propInfoDialog:create(container,item,layerNum,isUseLocal,isAddBg,addDesc,descColor,isFile,isAccOrFrag,hideNum,isOwn,isHuoxianmingjianggai,noIconSize,replaceNumStr,btnName,btnHandler,isHideOwn)
    local td=self:new()
    td:init(container,item,layerNum,isUseLocal,isAddBg,addDesc,descColor,isFile,isAccOrFrag,hideNum,isOwn,isHuoxianmingjianggainoIconSize,replaceNumStr,btnName,btnHandler,isHideOwn)
    self.isUseAmi=true
end


function propInfoDialog:init(parent,item,layerNum,isUseLocal,isAddBg,addDesc,descColor,isFile,isAccOrFrag,hideNum,isOwn,isHuoxianmingjianggainoIconSize,replaceNumStr,btnName,btnHandler,isHideOwn)
    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
	local capInSet1 = CCRect(10, 10, 1, 1)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    if addDesc then
        dialogBg:setContentSize(CCSizeMake(500,400))
    else
        dialogBg:setContentSize(CCSizeMake(500,350))
    end
    if btnName then
      local height=dialogBg:getContentSize().height
      height=height+50
      dialogBg:setContentSize(CCSizeMake(500,height))

      local function callBack( ... )
        if btnHandler then
          btnHandler()
          PlayEffect(audioCfg.mouseClick)
          self:close()
        end
      end
      local confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",callBack,nil,btnName,25,11)
      confirmItem:setAnchorPoint(ccp(0.5,0))
      local confirmMenu=CCMenu:createWithItem(confirmItem)
      confirmMenu:setTouchPriority(-(layerNum-1)*20-4)
      confirmMenu:setPosition(dialogBg:getContentSize().width/2,30)
      dialogBg:addChild(confirmMenu)
    end

    if item.type=="airs" then
        local aType = string.sub(item.key,1,1)
        local bType = string.sub(item.key,1,2)
        if aType=="s" and bType=="sf" and airshipCfg and warAirShipVoApi then
            local cfg=airshipCfg.sfragmentList[item.key]
            if cfg then
                if cfg.aid then
                    local info=warAirShipStrengApi:getInfoById(cfg.aid)
                    local function showInfo()
                        warAirShipVoApi:showTFLvPanel(layerNum, info, true)
                        self:close()
                    end
                    G_addSp(dialogBg, ccp(G_getW(dialogBg)-50, G_getH(dialogBg)-50), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=layerNum, callFun=showInfo})
                else
                    local function showInfo()
                        warAirShipVoApi:showHXLvInfo(layerNum, cfg.composeSid, nil, nil, "sure")
                        self:close()
                    end
                    G_addSp(dialogBg, ccp(G_getW(dialogBg)-50, G_getH(dialogBg)-50), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=layerNum, callFun=showInfo})
                end
            end
        end
    end

    --dialogBg:setContentSize(CCSizeMake(500,350))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local dialogBgHeight =dialogBg:getContentSize().height-20

    local function touch()

    end
    local spriteIcon
    local showBg = true
    if item.type=="h" and item.eType~="e" then
        spriteIcon=heroVoApi:getHeroIcon(item.key,1,false,touch)
    elseif item.type=="p" and item.equipId then
        eType=string.sub(item.equipId,1,1)
        if eType=="a" then
            spriteIcon=accessoryVoApi:getAccessoryIcon(item.equipId,nil,100,touch)
        elseif eType=="f" then
            spriteIcon=accessoryVoApi:getFragmentIcon(item.equipId,nil,100,touch)
        else
            spriteIcon = CCSprite:createWithSpriteFrameName(item.pic)
        end
    elseif item.type == "badge" then
        local afType=string.sub(item.key,1,2)
        if afType == "mf" then
          spriteIcon = medalVoApi:getMedalFragmentIcon(item.key,false,touch)
        elseif afType == "mw" then
          spriteIcon = medalVoApi:getMedalCfgIcon(item.key,touch)
        else
          spriteIcon = CCSprite:createWithSpriteFrameName(item.pic)
        end
    elseif item.type and item.type == "overload" and item.key ~= "exp" and item.key ~= "e1" and item.key ~= "wexp" and item.key ~= "bexp" then
        local olType=string.sub(item.key,1,1)
        if olType == "c" then--零件
            spriteIcon = planeOverLoadVoApi:getPartIcon(item.key,nil,nil,touch)
        elseif olType == "f" then--零件碎片
            spriteIcon = planeOverLoadVoApi:getPartFragmentIcon(item.key,nil,touch)
        elseif olType == "g" then--过载装置
            local cfgId=Split(item.key,"_")[1]
            local rank=tonumber(Split(item.key,"_")[2])
            spriteIcon = planeOverLoadVoApi:getDeviceIcon(cfgId,rank,nil,touch)
        end
    elseif isAccOrFrag==true then
        if item.eType=="a" then
            spriteIcon=accessoryVoApi:getAccessoryIcon(item.id,nil,100,touch)
        elseif item.eType=="f" then
            spriteIcon=accessoryVoApi:getFragmentIcon(item.id,nil,100,touch)
        else
            spriteIcon = CCSprite:createWithSpriteFrameName(item.pic)
        end
    elseif isFile==true then
        spriteIcon = LuaCCSprite:createWithFileName(item.pic,touch)
    elseif isAddBg==true then
        if noIconSize == true then
            spriteIcon = GetBgIcon(item.pic,nil,nil,nil,100)
        else
            spriteIcon = GetBgIcon(item.pic,nil,nil,80,100)
        end
    elseif item.type and item.type=="at" then
        spriteIcon = CCSprite:createWithSpriteFrameName(item.pic)
        aiTroopsVoApi:checkIcon(spriteIcon, item.key)
    elseif item.type and item.type=="dmt" then
        spriteIcon = G_getItemIcon(item,110,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    elseif item.type and (item.type=="me" or (item.type=="mecha" and (item.eType == "pr" or item.eType == "c"))) then
        spriteIcon = G_getItemIcon(item,100,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        if item.eType == "c" then
            showBg = false
        end
    else
        spriteIcon = CCSprite:createWithSpriteFrameName(item.pic)
    end
    spriteIcon:setAnchorPoint(ccp(0.5,0.5))
    if item.iconbg and item.iconbg~="" then
        if item.type == "minister" then
            local str=string.sub(item.key, 1, 2)
            if str=="mf" then
                spriteIcon:setScale(100/spriteIcon:getContentSize().width)
            else
                spriteIcon:setScale(80/spriteIcon:getContentSize().width)
            end
        elseif item.type == "p" or item.type == "ylc" or item.type == "drt" or item.type == "mecha" then
            spriteIcon:setScale(100/spriteIcon:getContentSize().width)
        else
            spriteIcon:setScale(80/spriteIcon:getContentSize().width)
        end
    else
      spriteIcon:setScale(100/spriteIcon:getContentSize().width)
    end
    if item.type == "badge" or item.type == "airs" then
        spriteIcon:setScale(100/spriteIcon:getContentSize().width)
    elseif item.type == "aum" then
        local eType=string.sub(item.key,1,1)
        if eType=="u" then
            local cfg = armyUniformVoApi:getUniformCfg(item.key)
            if cfg and cfg.position and cfg.position ~= 7 then
                local scaleValue = math.min((100 + 80)/spriteIcon:getContentSize().width,100/spriteIcon:getContentSize().height) 
                spriteIcon:setScale(scaleValue)
            end
        end
    end
    spriteIcon:setPosition(80,dialogBgHeight-80)
    self.container:addChild(spriteIcon,2)

    if (item.type and item.type=="p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].picNums~=nil and propCfg["p"..item.id].useGetResource~=nil) then
        spriteIcon:setScale(100/spriteIcon:getContentSize().width)
        -- 资源数量lb
        G_addLb(spriteIcon, ccp(G_getW(spriteIcon)/2, G_getH(spriteIcon) - 19), FormatNumber(propCfg["p"..item.id].picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
    end
    if (item.type and item.type=="p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].picNums~=nil and propCfg["p"..item.id].uesGetLimit~=nil) then
        spriteIcon:setScale(100/spriteIcon:getContentSize().width)
        -- 资源数量lb
        G_addLb(spriteIcon, ccp(G_getW(spriteIcon)/2, G_getH(spriteIcon) - 12), FormatNumber(propCfg["p"..item.id].picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
        -- G_addLb(spriteIcon, ccp(G_getW(spriteIcon)/2, G_getH(spriteIcon) - 19), FormatNumber(propCfg["p"..item.id].picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
    end


    if (item.type and item.type=="p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].iconsg~=nil) then
        local addSp = CCSprite:createWithSpriteFrameName(propCfg["p"..item.id].iconsg)
        if addSp then
            addSp:setAnchorPoint(ccp(0.5,0.5))
            addSp:setPosition(getCenterPoint(spriteIcon))
            spriteIcon:addChild(addSp)
        end
    end

    if item.type and item.type=="p" and item.id and propCfg["p"..item.id] then
        if propCfg["p"..item.id].composeGetProp~=nil and (propCfg["p"..item.id].iconSign1 == nil) then
          local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
          fragmentSp:setAnchorPoint(ccp(0,1))
          fragmentSp:setPosition(ccp(5,spriteIcon:getContentSize().height-5))
          spriteIcon:addChild(fragmentSp)
        elseif propCfg["p"..item.id].useGetRebate then
            local mPrice,gold,mType = G_getPriceBySection(propCfg["p"..item.id].useGetRebate[1])
            local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
            if G_isKakao()==true then
                priceStr = getlocal("buyGemsPrice2",{mPrice,mType})
            end
            local buyGemsPrice=GetTTFLabel(priceStr,G_t11)
            buyGemsPrice:setAnchorPoint(ccp(1,1))
            buyGemsPrice:setPosition(ccp(spriteIcon:getContentSize().width-10,spriteIcon:getContentSize().height-5))
            spriteIcon:addChild(buyGemsPrice)
        end
        if propCfg["p"..item.id].isNewPic and propCfg["p"..item.id].isNewPic == 1 then
            spriteIcon:setScale(1)
        end
        if propCfg["p"..item.id].iconSign1 then -- 加速道具左上角时间的标记
            local picStr = propCfg["p"..item.id].iconSign1
            G_addSp(spriteIcon, ccp(0, G_getH(spriteIcon)), picStr, {anchorCcp=ccp(0,1), childNum=1,scale=(1 / spriteIcon:getScale())})
        end

        if propCfg["p"..item.id].iconSign2 then -- 右上角标记
            local picStr = propCfg["p"..item.id].iconSign2
            G_addSp(spriteIcon, ccp(G_getW(spriteIcon), G_getH(spriteIcon)), picStr, {anchorCcp=ccp(1,1), childNum=1,scale=(1 / spriteIcon:getScale())})
        end

        if propCfg["p"..item.id].iconSign3 then -- 左下角标记
            local picStr = propCfg["p"..item.id].iconSign3
            G_addSp(spriteIcon, ccp(0, 0), picStr, {anchorCcp=ccp(0,0), childNum=1,scale=(1 / spriteIcon:getScale())})
        end

        if propCfg["p"..item.id].et then -- 负熵标记
            local lbEt = G_addLb(spriteIcon, ccp(G_getW(spriteIcon)-5, G_getH(spriteIcon)-15), propCfg["p"..item.id].et, 18, {anchorCcp=ccp(1,0.5)})
            G_addSp(spriteIcon,ccp(G_getPx(lbEt)-G_getW(lbEt)-5, G_getPy(lbEt)),"entropy_expIcon.png",{anchorCcp = ccp(1, 0.5), scale=0.3})
        end
    end

    if item.type and item.type=="aw" and item.key ~= "exp" and item.key ~= "y1" then
        local afType=string.sub(item.key,1,2)
        if afType=="af" then
            local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
            fragmentSp:setAnchorPoint(ccp(0,1))
            fragmentSp:setPosition(ccp(10,spriteIcon:getContentSize().height-10))
            spriteIcon:addChild(fragmentSp)
        end
    elseif item.type and item.type=="tac" and item.eType == "d" then
        local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
        fragmentSp:setAnchorPoint(ccp(0,1))
        fragmentSp:setPosition(ccp(10,spriteIcon:getContentSize().height-10))
        spriteIcon:addChild(fragmentSp)
    elseif item.type and item.type=="relic" and item.eType=="f" then
        local fragmentSp = CCSprite:createWithSpriteFrameName("relic_fragment.png")
        fragmentSp:setAnchorPoint(ccp(0,1))
        fragmentSp:setPosition(ccp(0,spriteIcon:getContentSize().height))
        spriteIcon:addChild(fragmentSp)
    elseif item.type and (item.type=="bjx" or item.type=="airs" or item.type=="drt") and item.mPic then
        local iconW=G_getW(spriteIcon)
        local iconH=G_getH(spriteIcon)
        G_addSp(spriteIcon, ccp(iconW-20, iconH-20), item.mPic , {scale=1, anchorCcp=ccp(0.5,0.5)})
    end
    
    -- 判断图标是否需要背景
    if item.iconbg and item.iconbg~="" and showBg == true then
        local iconBg = CCSprite:createWithSpriteFrameName(item.iconbg)
        iconBg:setAnchorPoint(ccp(0.5,0.5))
        iconBg:setPosition(spriteIcon:getPosition())
        self.container:addChild(iconBg,1)
        iconBg:setScale(100/iconBg:getContentSize().width)    
    end

    local nameStr=item.name
    if item and item.type and item.type=="c" then
      nameStr=getlocal(item.name,{item.num})
    end
    if isHuoxianmingjianggai==true then
      nameStr=nameStr .. "(" .. getlocal("active_mingjiang_soul") .. ")"
    end
    local nameSize=G_textSize 
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        nameSize=25
    end
    local lbName=GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbName:setPosition(140,dialogBgHeight-50)
    lbName:setAnchorPoint(ccp(0,0.5));
    self.container:addChild(lbName,2)
    lbName:setColor(G_textColor)
    
    -- local lbNum=GetTTFLabel(getlocal("propInfoNum",{item.num}),25)
    local lbNum = nil
    if replaceNumStr and replaceNumStr~="" then
      lbNum=GetTTFLabel(replaceNumStr,G_t6)
    elseif isOwn == true then
      lbNum=GetTTFLabel(getlocal("ownedGem",{item.num}),G_t6)
    elseif item.type == "c" then
      lbNum=GetTTFLabel(getlocal("buffLv",{item.num}),G_t6)
    elseif item.type=="r" then
        local hasNum = item.hasNum or item.num
        local numStr = FormatNumber(hasNum)--.." / "..FormatNumber(item.num)
        lbNum=GetTTFLabel(getlocal("propInfoNum",{numStr}),G_t6)
        -- if lbNum and hasNum<item.num then
        --     lbNum:setColor(G_ColorRed)
        -- end
    elseif item.type == "mechaGame" and string.sub(item.key,1,1) == "b" then
        local numStr = getlocal("armorMatrix_suit_add_attr", {item.num*100})
        lbName:setString(nameStr.." "..numStr)
    else
      if isHuoxianmingjianggai==true then
        lbNum=GetTTFLabel(getlocal("propInfoNum",{170}),G_t6)
      else
          if item.num and type(item.num)=="string" then--名将试炼支持显示数量区间
              lbNum=GetTTFLabel(getlocal("propInfoNum",{item.num}),G_t6)
          elseif item.num and tonumber(item.num)>0 then
              lbNum=GetTTFLabel(getlocal("propInfoNum",{item.num}),G_t6)
          end
      end
    end
    if lbNum~=nil then
    lbNum:setPosition(140,dialogBgHeight-100)
    lbNum:setAnchorPoint(ccp(0,0.5));
    self.container:addChild(lbNum,2)
    if hideNum == true then
      lbNum:setVisible(false)
        end
    end
    local labelSize = CCSize(450, 0);
    local desc = ""
    if item.desc then
        desc = getlocal(item.desc)
        if item.descParam then
            desc = getlocal(item.desc,item.descParam)
        end
        if isUseLocal then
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
        elseif item and item.type and item.type == "h" and item.eType and item.eType == "s" then
            local heroCfg = heroListCfg["h"..item.id]
            local sid = heroCfg.fusionId
            local maxNum=heroCfg.fusion.soul[sid]
            desc=getlocal(item.desc,{maxNum,getlocal(heroCfg.heroName)})
        end
    end

    local lbDescription=GetTTFLabelWrap(desc,G_getLS(22,20),labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(30,dialogBgHeight-170)
    lbDescription:setAnchorPoint(ccp(0,1));
    self.container:addChild(lbDescription,2)
    if descColor then
        lbDescription:setColor(descColor)
    end

    local addDescLb
    if addDesc then
        local lbAddDesc=GetTTFLabelWrap(addDesc,G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbAddDesc:setPosition(30,dialogBgHeight-160)
        lbAddDesc:setAnchorPoint(ccp(0,0.5))
        self.container:addChild(lbAddDesc,2)
        lbAddDesc:setColor(G_ColorYellow)
        addDescLb=lbAddDesc
    end
    if btnName then
      if addDescLb then
        lbDescription:setPosition(30,dialogBgHeight-180-addDescLb:getContentSize().height/2-lbDescription:getContentSize().height/2)
      else
        lbDescription:setPosition(30,dialogBgHeight-180)
      end
    end

    if item.type=="aw" and addDescLb~=nil then
        lbDescription:setPosition(30,dialogBgHeight-180)
        addDescLb:setPosition(30,lbDescription:getPositionY()-lbDescription:getContentSize().height/2-15-addDescLb:getContentSize().height/2)
    end

    local ownNumPosX = 30
    local ownNumPosY = dialogBgHeight - 135

    if item.type == "mecha" and item.eType == "c" then
        isHideOwn = true
    end

    if isHideOwn==true then
    else
      self:addPropOwnNum(item,ownNumPosX,ownNumPosY)
    end

    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()

end

-- 显示当前拥有数量
function propInfoDialog:addPropOwnNum(item,posX,posY)
    if item.type == "elite" and eliteShipVoApi:isOpen() == false then
        do return end
    end
    local function getNumCallBack(numTb)
        local propNum = numTb[1]
        if propNum and propNum>=0 then
            local ownNumLb = GetTTFLabel(getlocal("ownedGem",{propNum}),G_t6)
            ownNumLb:setAnchorPoint(ccp(0,1))
            ownNumLb:setPosition(posX,posY)
            if self.container then
                self.container:addChild(ownNumLb,2)
            end
        end
    end
    G_getModuleNumByItemId({item},getNumCallBack)
end

--显示面板,加效果
function propInfoDialog:show()

    --if self.isUseAmi~=nil then
       local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
       local function callBack()
           base:cancleWait()
       end
       local callFunc=CCCallFunc:create(callBack)
       
       local scaleTo1=CCScaleTo:create(0.1, 1.1);
       local scaleTo2=CCScaleTo:create(0.07, 1);

       local acArr=CCArray:create()
       acArr:addObject(scaleTo1)
       acArr:addObject(scaleTo2)
       acArr:addObject(callFunc)
        
       local seq=CCSequence:create(acArr)
       self.container:runAction(seq)
   --end
   
   
end

function propInfoDialog:close()

    if self.isUseAmi~=nil then
    local function realClose()
    self.touchDialogBg:removeFromParentAndCleanup(true)
        return self:realClose()
    end
   local fc= CCCallFunc:create(realClose)
    local scaleTo1=CCScaleTo:create(0.1, 1.1);
   local scaleTo2=CCScaleTo:create(0.07, 0.8);

   local acArr=CCArray:create()
   acArr:addObject(scaleTo1)
   acArr:addObject(scaleTo2)
   acArr:addObject(fc)
    
   local seq=CCSequence:create(acArr)
   self.container:runAction(seq)
   else
        self:realClose()

   end
   
   
end
function propInfoDialog:realClose()
    self.container:removeFromParentAndCleanup(true)
    self.container=nil

end
function propInfoDialog:tick()

    
end

function propInfoDialog:dispose() --释放方法

 self.touchDialogBg=nil
    self.container=nil
    for k,v in pairs(self.pp4) do
         k=nil
         v=nil
    end

    self.have4=nil
end
