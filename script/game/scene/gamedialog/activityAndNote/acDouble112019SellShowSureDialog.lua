acDouble112019SellShowSureDialog=smallDialog:new()
function acDouble112019SellShowSureDialog:new()
    local nc={
     	   	touchDialogBg,
        }
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acDouble112019SellShowSureDialog:init(callBack,cancleCallBack,isShowClose,costNum,halfNum,isSpe,subGold,parent,item,layerNum,isUseLocal,isAddBg,addDesc,descColor,isFile,isAccOrFrag,hideNum,isOwn,isHuoxianmingjianggai)
    local strSize2 = G_getLS(25,20)
    local diaHeighT = G_getLS(400,450)
    local tip1Height = G_getLS(0,20)
    local tip2Height = G_getLS(30,60)
    local function touchDialog()
        -- PlayEffect(audioCfg.mouseClick)
        -- self:close()
    end
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchDialog);
    dialogBg:setContentSize(CCSizeMake(540,diaHeighT))
    self.bgLayer=dialogBg
    self.dialogLayer:addChild(self.bgLayer,1)

    -- 标题
    local titleLb = G_addLb(dialogBg, ccp(G_getW(dialogBg)/2,G_getH(dialogBg)-22.5), getlocal("activity_xpzp_tab2_new_price2"), G_t4, {anchorCcp=ccp(0.5, 0.5)})
    titleLb:setColor(G_ColorWhite)
    -- 底图
    G_addSp(dialogBg,ccp(G_getW(dialogBg)/2, G_getH(dialogBg)-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    self.touchDialogBg:setContentSize(G_VisibleSize)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:addChild(self.touchDialogBg)
    
    local dialogBgHeight =dialogBg:getContentSize().height-20
    local dialogBgWidth  =dialogBg:getContentSize().width-5


	if isShowClose==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
        local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
        closeBtnItem:setPosition(0,0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(dialogBgWidth-closeBtnItem:getContentSize().width,dialogBgHeight-closeBtnItem:getContentSize().height))
        self.bgLayer:addChild(self.closeBtn)
    end

    -- 代金券啥的描述
    if isSpe ==true then
        local fsize = G_getLS(20,18)
        local descX = dialogBgWidth*0.5
        local descBeginY = 140
        
        local vo=acDouble112019VoApi:getAcVo()
        subGold =tonumber(subGold)
        local lastSubGold = G_clone(halfNum)
        if subGold and subGold >0 then
            if halfNum-subGold >= math.floor(halfNum*(1-vo.rate)) then
                halfNum =halfNum-subGold
            else
                halfNum =lastSubGold-math.floor(lastSubGold*vo.rate)
                subGold =math.floor(lastSubGold*vo.rate)
            end
            local daibiTip2=G_addWrapLb(self.bgLayer, ccp(descX, descBeginY), getlocal("activity_double112019_daibiTip2",{subGold}), fsize, dialogBgWidth-20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=2})
            daibiTip2:setColor(G_ColorGreen)
            descBeginY = descBeginY + G_getH(daibiTip2) + 5
        end

        local daibiTip=G_addWrapLb(self.bgLayer, ccp(descX, descBeginY), getlocal("activity_double112019_daibiTip",{vo.rate*100}), fsize, dialogBgWidth-20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=2})
        daibiTip:setColor(G_ColorOrange)
    end

    -- 关闭按钮
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if cancleCallBack~=nil then
            cancleCallBack()
         end
         self:close()
    end
    local cancleItem =GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",cancleHandler,2)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleItem:setAnchorPoint(ccp(1,1))
    cancleItem:setScale(0.9)
    cancleMenu:setPosition(ccp(dialogBg:getContentSize().width-15,dialogBg:getContentSize().height-8))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    
    --确定按钮
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        callBack()
        self:close()
    end
    local sureItem = G_addBtn(self.bgLayer,layerNum,ccp(G_getW(dialogBg)/2, 28),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",sureHandler,{anchorCcp=ccp(0.5,0), childNum=2})
    
    local needPosY = sureItem:getContentSize().height
    -- 原价
    local goldIcon = G_addSp(sureItem,ccp(G_getW(sureItem)/2-10, needPosY+40),"IconGold.png",{anchorCcp=ccp(1, 0.5),childNum=1, scale=0.9})
	local costStr=G_addLb(sureItem, ccp(G_getW(sureItem)/2-12, goldIcon:getPositionY()), tonumber(costNum), 18, {anchorCcp=ccp(0, 0.5), childNum=2})
    costStr:setColor(G_ColorRed)
    local rline = G_addSp(sureItem,ccp(G_getW(sureItem)/2, goldIcon:getPositionY()),"redline.jpg",{anchorCcp=ccp(0.5, 0.5),childNum=3})
    rline:setScaleX((G_getW(goldIcon)+G_getW(costStr)+5)/rline:getContentSize().width)

    -- 现价
    local goldIcon2 = G_addSp(sureItem,ccp(G_getW(sureItem)/2-15, needPosY+15),"IconGold.png",{anchorCcp=ccp(1, 0.5),childNum=1})
    local halfStr = G_addLb(sureItem, ccp(G_getW(sureItem)/2-10, goldIcon2:getPositionY()), tonumber(halfNum), 18, {anchorCcp=ccp(0, 0.5), childNum=2})

    -- 道具图标
    local itemW = 80
    local iconX = 45
    local iconY = diaHeighT - 90
    local spriteIcon, spScale = G_getItemIcon(item, itemW, false)
    -- spriteIcon:setTouchPriority(-(layerNum - 1) * 20 - 3)
    spriteIcon:setAnchorPoint(ccp(0, 1))
    spriteIcon:setPosition(ccp(iconX, iconY))
    self.bgLayer:addChild(spriteIcon, 1)

    -- if item.type == "p" then
    --     G_showPropDetail2(item.key, spriteIcon, nil, nil, layerNum, nil, -326, nil, -(layerNum - 1) * 20 - 4)
    -- end
    
    -- 道具数量
    if item.num then
        local picNumsStr = GetTTFLabel("x"..item.num, 18)
        local thiPos = ccp(iconX+itemW-5, iconY-itemW+5)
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

    -- 名字
    local lbX = 150
    local lbBeginX = diaHeighT - 90
    local nameStr=item.name
    if item and item.type and item.type=="c" then
        nameStr=getlocal(item.name,{item.num})
    end
    if isHuoxianmingjianggai==true then
        nameStr=nameStr .. "(" .. getlocal("active_mingjiang_soul") .. ")"
    end
    local lbName=G_addWrapLb(self.bgLayer, ccp(lbX, lbBeginX), nameStr, G_getLS(22, 20), 370, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    lbName:setColor(G_ColorYellowPro)

    -- 描述
    local labelSize = CCSize(350, 0);
    local desc=""

    if (item.eType=="c" and item.type=="w") or (item.type=="aw" and item.key=="exp") then
        desc=item.desc
    else
        desc=getlocal(item.desc)
    end

    if isUseLocal or (item and item.type=="w" and item.eType=="f") then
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
    local lbDescription=G_addWrapLb(self.bgLayer, ccp(lbX, lbBeginX-G_getH(lbName)-10), desc, G_getLS(18, 16), 370, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})

    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.dialogLayer,layerNum+1)
    self:show()
end
