armorMatrixDialog=commonDialog:new()

function armorMatrixDialog:new()
    local nc={
    	tankPos=1,
	    clayer=nil,            --背景sprite
		layerNum=nil,
		type = 0,
		-- nc.parentLayer=nil,
		isShowTank=nil,
		touchRect=CCRect(0,60,G_VisibleSizeWidth,320),
		iconTab={},
		posTab={},
		-- queueNumTab={},
	    touchArr={},
		multTouch=false,
		isMoved=false,
		firstOldPos=nil,
		secondOldPos=nil,
		touchedIcon=nil,
		touchedId=0,
		movedType=0, --0 原始 1 准备动  2正在动  3点在空白了
		iconLength=0,
		--移动到的
		movedIcon=nil,
		movedId=0,
		touchedScaleX=1,
		touchedScaleY=1,
		isShowTank=1,
		-- iconSize=60,
        headerBg=nil,
        bgWidth=615,
        adaptSpacey=0,
        equippedNumLb=nil,
        newsIcon = nil,
	}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/armorMatrix/armorMatrixImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banbenImage.plist")
    return nc
end

--设置对话框里的tableView
function armorMatrixDialog:initTableView()
    self.limitH=400

    self.panelLineBg:setVisible(false)

    local topSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "armorMatrix_bkg1.jpg", {anchorCcp=ccp(0.5,1)})
    local bottomBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "armorMatrix_bkg2.png", {anchorCcp=ccp(0.5,0)})

    local equipedNum,equipedMaxNum=armorMatrixVoApi:getEquipedNum()
    self.equippedNumLb=GetTTFLabelWrap(getlocal("armorMatrix_has_equipped",{equipedNum,equipedMaxNum}),22,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)--,fontType)
    self.equippedNumLb:setPosition(ccp(320,90))
    bottomBkg:addChild(self.equippedNumLb,1)

    self:initHeader(topSp)
    self:initBottom(bottomBkg)
    self:initBtn(bottomBkg)

    local function dialogListener(event,data)
        if self and self.bgLayer then
            self:refreshUI()
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("armorMatrix.dialog.refresh",self.dialogListener)

    self:refresNewsTip()

    local isHasGUid=false
    -- 检测是否引导过装甲矩阵
    if base.armor==1 and otherGuideMgr:checkGuide(28)==false then
        isHasGUid=true
        eventDispatcher:dispatchEvent("guid.armor.start")
    end

    if G_getCache("hcgc_task_guid10")=="true" then
        if isHasGUid==false then
            hcgcGuide:toNextStep(10, 2, "hcgc_task_guid10")
        else
            hcgcGuide:stopGuide()
            G_setCache("hcgc_task_guid10", "false")
        end
    end
end

function armorMatrixDialog:initBtn(bottomBkg)
    local function getFun()
        armorMatrixVoApi:showRecruitDialog(self.layerNum+1)
    end

    local function shopFun()
        local function shopCloseCallBack()
            self:refreshUI()
        end
        allShopVoApi:showAllPropDialog(self.layerNum+1,"armorMatrix",nil,shopCloseCallBack)
    end

    local function setFun()
        local function refreshCalback(data)
            self:refreshUI()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_use_success"),30)
        end
        local line,line2=self.tankPos,nil
        local armors,isEmpty,isSame=armorMatrixVoApi:getBestArmor(self.tankPos)
        if isEmpty==false then
            if isSame==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_equip_same"),30)
            else
                armorMatrixVoApi:armorAssembly(line,line2,armors,refreshCalback)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_empty"),30)
        end
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==33)then
            otherGuideMgr:toNextStep(34)
        end
    end

    local getBtn=G_addBtn(bottomBkg, self.layerNum, ccp(G_SW*0.5-162,10), getlocal("recruit"), "newUI_btn4.png", "newUI_btn4.png", getFun, {anchorCcp=ccp(0.5,0)})

    -- 数字小图标
    local newsIcon =CCSprite:createWithSpriteFrameName("NumBg.png")
    newsIcon:setAnchorPoint(CCPointMake(1,0.5))
    newsIcon:setPosition(ccp(getBtn:getContentSize().width+5,getBtn:getContentSize().height-10))
    newsIcon:setVisible(false)
    newsIcon:setScale(1.3)
    getBtn:addChild(newsIcon)
    self.newsIcon=newsIcon
    
    local newsNumLabel = GetTTFLabel("0",20)
    newsNumLabel:setPosition(ccp(newsIcon:getContentSize().width/2,newsIcon:getContentSize().height/2))
    newsNumLabel:setTag(11)
    newsIcon:addChild(newsNumLabel,1)
    self:refresNewsIcon()

    if armorMatrixVoApi:checkArmorShopOpen()==true then
        -- 橙色商店
        G_addBtn(bottomBkg, self.layerNum, ccp(G_SW*0.5,10), getlocal("market"), "newUI_btn5.png", "newUI_btn5.png", shopFun, {anchorCcp=ccp(0.5,0)})
    end

    G_addBtn(bottomBkg, self.layerNum, ccp(G_SW*0.5+162,10), getlocal("armorMatrix_equip"), "newUI_btn5.png", "newUI_btn5.png", setFun, {anchorCcp=ccp(0.5,0)})


    local function goBag()
        armorMatrixVoApi:showBagDialog(self.layerNum+1)
    end
    G_addBtn(bottomBkg, self.layerNum, ccp(600,35), "", "armorMatrix_btn3.png", "armorMatrix_btn3.png", goBag, {anchorCcp=ccp(0.5,0)})
    G_addLb(bottomBkg, ccp(600, 10), getlocal("armorMatrix_bag_title"), G_getLS(18,14), {anchorCcp=ccp(0.5,0)})

    local function infoFun()
        armorMatrixVoApi:showDescSmallDialog(self.layerNum+1)
    end
    G_addBtn(bottomBkg, self.layerNum, ccp(500, 85), "", "new_info_btn.png", "new_info_btn.png", infoFun, {anchorCcp=ccp(0.5,0.5)})
    

end

function armorMatrixDialog:initHeader(topSp)
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local headerBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
    headerBg:setContentSize(CCSizeMake(G_SW,G_SH))
    headerBg:ignoreAnchorPointForPosition(false)
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setIsSallow(false)
    headerBg:setTouchPriority(-(self.layerNum-1)*20-1)
    headerBg:setPosition(ccp(G_SW*0.5, G_SH-G_is5x(90, 50)))
    self.bgLayer:addChild(headerBg,1)
    headerBg:setOpacity(0)
    self.headerBg=headerBg

    local shipSp=G_addSp(topSp, ccp(G_SW*0.5, G_getH(topSp)-150), "armorMatrix_ship.png", {anchorCcp=ccp(0.5,0.5)})
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    shipSp:setBlendFunc(blendFunc)

    local function onSuit(object,fn,tag)
        if self.buffBg then
            local function callBack4()
                armorMatrixVoApi:showSuitDialog(self.layerNum+1,self.tankPos)
            end
            local callFunc=CCCallFunc:create(callBack4)

            local scaleTo1=CCScaleTo:create(0.1,0.9,0.9)
            local scaleTo2=CCScaleTo:create(0.1,1,1)

            local acArr=CCArray:create()
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            self.buffBg:runAction(seq)
        end
    end
    self.buffBg=G_addScale9Sp(topSp, ccp(G_SW*0.5, G_getH(topSp)-G_is5x(260, 200)), "amBuffBorder.png", CCRect(100, 50, 1, 1), CCSizeMake(280, 130), {anchorCcp=ccp(0.5,1), childNum=4, callFun=onSuit, layerNum=self.layerNum} )  

    G_addLb(self.buffBg, ccp(G_getW(self.buffBg)*0.5, G_getH(self.buffBg)-25), getlocal("armorMatrix_set_effect"), 20, {anchorCcp=ccp(0.5,0)})
    

    local strSize2=G_getLS(20,14)

    G_addScale9Sp(headerBg, ccp(20, G_is5x(530, 450)), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-40, 120), {anchorCcp=ccp(0, 0), childNum=1})
    for i=1,6 do
        local function clickHandler( ... )
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            --是否装备
            local mid,id,lv=armorMatrixVoApi:getEquipedData(self.tankPos,i)
            if mid and id and id~=0 then
                --信息小面板
                armorMatrixVoApi:showInfoSmallDialog(id,self.layerNum+1,true)
            else
                armorMatrixVoApi:showSelectDialog(self.tankPos,i,self.layerNum+1)
            end
        end
        local spScale=1
        local tag=2100+i
        local yDiff = 115
        if G_VisibleSizeHeight<1136 then
            spScale = 1
            yDiff = 108
        end
        local px=i%2==0 and 560 or 80
        local py=G_SH-100-math.floor((i-1)/2)*yDiff
        local graySp=LuaCCSprite:createWithSpriteFrameName("amIconBgGray.png",clickHandler)
        graySp:setTouchPriority(-(self.layerNum-1)*20-4)
        graySp:setPosition(ccp(px,py))
        graySp:setTag(tag)
        headerBg:addChild(graySp,1)
        graySp:setScale(spScale)
        -- 加号
        -- local addSp = CCSprite:createWithSpriteFrameName("st_addIcon.png")
        local addSp = CCSprite:createWithSpriteFrameName("amIconAdd.png")
        -- addSp:setScale(1)
        addSp:setPosition(getCenterPoint(graySp))
        graySp:addChild(addSp)
        -- 忽隐忽现
        local fade1 = CCFadeTo:create(0.8,55)
        local fade2 = CCFadeTo:create(0.8,255)
        local seq = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatEver = CCRepeatForever:create(seq)
        addSp:runAction(repeatEver)
        local newsTip=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function ()end)
        newsTip:setScale(0.5)
        newsTip:setPosition(ccp(graySp:getContentSize().width-15,graySp:getContentSize().height-15))
        newsTip:setTag(3100)
        graySp:addChild(newsTip,9)
        newsTip:setVisible(false)
        
        local function onClick( ... )
        end
        local mid,id,lv=armorMatrixVoApi:getEquipedData(self.tankPos,i)
        -- print("mid,id,lv~~~~~~~",mid,id,lv)
        if mid and id and id~=0 then
            local amIcon=armorMatrixVoApi:getArmorMatrixIcon(mid,100,100,onClick,lv)
            -- amIcon:setScale(90/amIcon:getContentSize().width)
            amIcon:setPosition(getCenterPoint(graySp))
            amIcon:setTag(tag)
            graySp:addChild(amIcon,1)
        end
        local lineIndex=i
        local anchorX,anchorY=0,0
        local posx,posy=px-graySp:getContentSize().width/2*spScale+2,py+25
        local lbx,kAlignment=px-graySp:getContentSize().width/2*spScale-5,kCCTextAlignmentLeft
        local pointx,pointy=0,0
        -- if i==4 then
        --     tankLineSp:setFlipX(true)
        -- end
        if math.ceil(i/2)==1 then
            anchorY=1
            posy=py+30
        else
            -- pointy=tankLineSp:getContentSize().height
        end
        if i%2==0 then
            anchorX=1
            -- tankLineSp:setFlipX(true)
            kAlignment=kCCTextAlignmentRight
        else
            posx=px+graySp:getContentSize().width/2*spScale-2
            lbx=px+graySp:getContentSize().width/2*spScale+5
            -- pointx=tankLineSp:getContentSize().width
        end
        
        self:resetAttribute(i)
    end

    self:initSuit()

	-- local itemScale = 0.8
 --    local itemPy
 --    if G_isIphoneX() == true then
 --        itemPy = -30
 --    elseif G_isIphone5() == true then
 --        itemPy = 40+self.adaptSpacey
 --    else
 --        itemPy = 65+self.adaptSpacey
 --    end
 --    --招募
 --    local function onRecruit()
	-- 	if G_checkClickEnable()==false then
 --            do
 --                return
 --            end
 --        else
 --            base.setWaitTime=G_getCurDeviceMillTime()
 --        end
 --        PlayEffect(audioCfg.mouseClick)

 --        armorMatrixVoApi:showRecruitDialog(self.layerNum+1)
	-- end
	-- local recruitItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onRecruit,nil,getlocal("recruit"),G_t10)
	-- recruitItem:setScale(itemScale)
	-- local recruitMenu=CCMenu:createWithItem(recruitItem)
	-- recruitMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	-- recruitMenu:setAnchorPoint(ccp(0.5,0.5))
 --    if G_VisibleSizeHeight>960 then
 --    	recruitMenu:setPosition(ccp(80,itemPy))
 --    else
 --        recruitMenu:setPosition(ccp(85,itemPy))
 --    end
	-- headerBg:addChild(recruitMenu,1)

 --    if armorMatrixVoApi:checkArmorShopOpen()==true then
 --        -- 橙色商店
 --        local function showShop()
 --            if G_checkClickEnable()==false then
 --                do
 --                    return
 --                end
 --            else
 --                base.setWaitTime=G_getCurDeviceMillTime()
 --            end
 --            PlayEffect(audioCfg.mouseClick)
 --            local function shopCloseCallBack()
 --                self:refreshUI()
 --            end
 --            allShopVoApi:showAllPropDialog(self.layerNum+1,"armorMatrix",nil,shopCloseCallBack)
 --        end
 --        local shopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showShop,nil,getlocal("market"),G_t10)
 --        shopItem:setScale(itemScale)
 --        local shopMenu=CCMenu:createWithItem(shopItem)
 --        shopMenu:setTouchPriority(-(self.layerNum-1)*20-4)
 --        shopMenu:setAnchorPoint(ccp(0.5,0.5))
 --        shopMenu:setPosition(ccp(235,itemPy))
 --        headerBg:addChild(shopMenu,1)
 --    end

 --    -- 数字小图标
 --    local newsIcon =CCSprite:createWithSpriteFrameName("NumBg.png")
 --    newsIcon:setAnchorPoint(CCPointMake(1,0.5))
 --    newsIcon:setPosition(ccp(recruitItem:getContentSize().width+5,recruitItem:getContentSize().height-10))
 --    newsIcon:setVisible(false)
 --    newsIcon:setScale(1.3)
 --    recruitItem:addChild(newsIcon)
 --    self.newsIcon=newsIcon
    
 --    local newsNumLabel = GetTTFLabel("0",G_t11)
 --    newsNumLabel:setPosition(ccp(newsIcon:getContentSize().width/2,newsIcon:getContentSize().height/2))
 --    newsNumLabel:setTag(11)
 --    newsIcon:addChild(newsNumLabel,1)
 --    self:refresNewsIcon()

 --    --仓库
	-- local function goBag()
	-- 	if G_checkClickEnable()==false then
 --            do
 --                return
 --            end
 --        else
 --            base.setWaitTime=G_getCurDeviceMillTime()
 --        end
 --        PlayEffect(audioCfg.mouseClick)

 --        armorMatrixVoApi:showBagDialog(self.layerNum+1)
	-- end
	-- local bagItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",goBag,nil,getlocal("armorMatrix_bag_title"),G_t8)
	-- bagItem:setScale(itemScale)
	-- local bagMenu=CCMenu:createWithItem(bagItem)
	-- bagMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	-- bagMenu:setAnchorPoint(ccp(0.5,0.5))
	-- bagMenu:setPosition(ccp(headerBg:getContentSize().width-280+50,itemPy))
	-- headerBg:addChild(bagMenu,1)

 --    --一键装备
	-- local function onEquip()
	-- 	if G_checkClickEnable()==false then
 --            do
 --                return
 --            end
 --        else
 --            base.setWaitTime=G_getCurDeviceMillTime()
 --        end
 --        PlayEffect(audioCfg.mouseClick)
 --        local function refreshCalback(data)
 --            self:refreshUI()
 --            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_use_success"),30)
 --        end
	--     local line,line2=self.tankPos,nil
 --        local armors,isEmpty,isSame=armorMatrixVoApi:getBestArmor(self.tankPos)
 --        if isEmpty==false then
 --            if isSame==true then
 --                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_equip_same"),30)
 --            else
 --                armorMatrixVoApi:armorAssembly(line,line2,armors,refreshCalback)
 --            end
 --        else
 --            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_empty"),30)
 --        end
 --        -- 引导下一步
 --        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==33)then
 --            otherGuideMgr:toNextStep(34)
 --        elseif G_getCache("hcgc_task_guid10")=="true" then
 --            hcgcGuide:toNextStep(10, 3, "hcgc_task_guid10")
 --        end
	-- end
	-- local equipItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onEquip,nil,getlocal("armorMatrix_equip"),G_t8)
	-- equipItem:setScale(itemScale)
	-- local equipMenu=CCMenu:createWithItem(equipItem)
	-- equipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	-- equipMenu:setAnchorPoint(ccp(0.5,0.5))
	-- equipMenu:setPosition(ccp(headerBg:getContentSize().width-80,itemPy))
	-- headerBg:addChild(equipMenu,1)

    -- local function showInfo()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     armorMatrixVoApi:showDescSmallDialog(self.layerNum+1)
    -- end
    -- local infoItem = GetButtonItem("amInfoBtn.png","amInfoBtn_Down.png","amInfoBtn_Down.png",showInfo,11,nil,nil)
    -- -- infoItem:setScale(0.9)
    -- local infoBtn = CCMenu:createWithItem(infoItem)
    -- infoBtn:setPosition(ccp(G_VisibleSizeWidth-75,290))
    -- infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    -- self.bgLayer:addChild(infoBtn,1)

    -- local bottomLineSp=CCSprite:createWithSpriteFrameName("amBottomLine.png")
    -- bottomLineSp:setPosition(ccp(headerBg:getContentSize().width/2,12))
    -- headerBg:addChild(bottomLineSp,1)
end

function armorMatrixDialog:initSuit()
    if self.buffBg then
        if self.buffIcon==nil then
            self.buffIcon={}
        end
        for k,v in pairs(self.buffIcon) do
            if v and v.removeFromParentAndCleanup then
                self.buffIcon[k]:removeFromParentAndCleanup(true)
                self.buffIcon[k]=nil
            end
        end
        local suitTb=armorMatrixVoApi:getMatrixSuit(self.tankPos)
        local firstValue = 0
        if suitTb then
            for k,v in pairs(suitTb) do
                if v and v.quality and v.num then
                    local quality,num,value,value2=v.quality,v.num,v.value or 0,v.value2 or 0
                    local function onSuit( ... )
                    end
                    local posTb=G_getIconSequencePosx(1,80,55,3)
                    local isGray=false
                    if value and value>0 then
                    else
                        isGray=true
                    end
                    local icon=armorMatrixVoApi:getSuitIcon(quality,num,55,onSuit,isGray)
                    -- icon:setTouchPriority(-(self.layerNum-1)*20-4)
                    if armorMatrixVoApi:checkArmorShopOpen()==true then
                        icon:setPosition(ccp(posTb[k],self.buffBg:getContentSize().height/2+5))
                    else
                        icon:setPosition(ccp(posTb[k],self.buffBg:getContentSize().height/2-15))
                    end
                    self.buffIcon[k]=icon
                    self.buffBg:addChild(icon,1)
                    firstValue = firstValue + value2
                end
            end
        end
        if armorMatrixVoApi:checkArmorShopOpen()==true then
            --方阵特效效果提升x%（增加类）
            local resAdd=G_addBuff("b40") or 0
            firstValue=math.floor(firstValue*(1+resAdd))

            local firstValueLb=GetTTFLabel(getlocal("player_boom_troops_name").."+"..firstValue,20,CCSizeMake(self.buffBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            firstValueLb:setAnchorPoint(ccp(0.5,0.5))
            firstValueLb:setPosition(ccp(self.buffBg:getContentSize().width/2,20))
            self.buffBg:addChild(firstValueLb,1)
            table.insert(self.buffIcon,firstValueLb)
        end
    end
end


--attType:1.攻击，2.血量，3.精准，4.闪避，5.暴击，6.坚韧
function armorMatrixDialog:resetAttribute(attType)
    local subPosX = 0
    if G_getCurChoseLanguage() =="ar" then
        subPosX = 15
    end
    if self.headerBg then
        local parent=self.headerBg
    	local labelSize,labelWidth,iconSize=20,140,45
    	-- local value=valueTb[attType]
    	local value=0
    	local attrStr,pic=armorMatrixVoApi:getAttrByType(attType)
        local attrTb=armorMatrixVoApi:getEquipedAttr(self.tankPos)
        if attrTb and attrTb[attType] then
            value=attrTb[attType]
        end
    	attrStr=attrStr..":+"..value.."%"
    	local tag=1010+attType
    	if parent and parent:getChildByTag(tag) then
    		local lb1=tolua.cast(parent:getChildByTag(tag),"CCLabelTTF")
    		lb1:setString(attrStr)
    	else
            local px,py=55+math.floor((attType-1)/2)*190,615-((attType-1)%2)*50+self.adaptSpacey*2-G_is5x(0, 80)
            local pos=ccp(px,py)
    		local sp=CCSprite:createWithSpriteFrameName(pic)
    		local iconScale=iconSize/sp:getContentSize().width
    	    sp:setAnchorPoint(ccp(0.5,0.5))
    	    sp:setPosition(pos)
    	    parent:addChild(sp,10)
    	    sp:setScale(iconScale)
    	    local lb=GetTTFLabelWrap(attrStr,G_t11,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    		lb:setAnchorPoint(ccp(0,0.5))
    	    lb:setPosition(ccp(pos.x+iconSize/2+5-subPosX,pos.y))
    	    lb:setTag(tag)
    	    parent:addChild(lb,10)
    	    -- lb:setColor(G_ColorYellowPro)
    	end
    end
end

function armorMatrixDialog:initBottom(bkg)
    local spacey=5+self.adaptSpacey
	local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local bottomBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
	bottomBg:setContentSize(CCSizeMake(self.bgWidth,290+self.adaptSpacey*2))
    bottomBg:ignoreAnchorPointForPosition(false)
    bottomBg:setAnchorPoint(ccp(0.5,0))
    bottomBg:setIsSallow(false)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
	bottomBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,25))
    bkg:addChild(bottomBg,1)
    bottomBg:setOpacity(0)


    local addx=-50
    self.posTab = { ccp(212+addx, 323),ccp(385+addx, 323),ccp(555+addx, 323),ccp(173+addx, 206),ccp(383+addx, 206),ccp(579+addx, 206) }
    self.btnBkgSpTb={}
    for i=1,6 do
        self.btnBkgSpTb[i]=G_addSp(bkg, self.posTab[i], "amTankPosBtnBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local xxsb=G_addSp(self.btnBkgSpTb[i], G_getC(self.btnBkgSpTb[i]), "amTankPosBtn_DownBkg.png", {anchorCcp=ccp(0.5,0.5), tag=101})
        xxsb:setVisible(self.tankPos==i)

        local posSp=G_addSp(bkg, self.posTab[i], "amTankPosBtn.png", {anchorCcp=ccp(0.5,0.5), childNum=20})
        local xxsb2=G_addSp(posSp, G_getC(posSp), "amTankPosBtn_Down.png", {anchorCcp=ccp(0.5,0.5), tag=101})
        xxsb2:setVisible(self.tankPos==i)

        if i<4 then
            self.btnBkgSpTb[i]:setScale(0.9)
            posSp:setScale(0.9)
        end

        self.iconTab[i] = posSp

        local numSp=CCSprite:createWithSpriteFrameName("amNum"..i..".png")
        numSp:setPosition(ccp(self.posTab[i].x, self.posTab[i].y-G_getH(posSp)*0.5*G_getS(posSp)+(i<4 and 18 or 22)))
        bkg:addChild(numSp,5)
    end

    self.clayer=CCLayer:create()
	self.bgLayer:addChild(self.clayer)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-2,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.clayer:setTouchEnabled(true)
end

function armorMatrixDialog:touchEvent(fn,x,y,touch)
    -- print("touchEvent",fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        -- if self.bgLayer:isVisible()==false then
        --     return 0
        -- end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        print("touch event",self.type,tId,isTouchedSoldier)
        if tIcon==nil or tId==0 then
            return 0
        end

        self.touchedIcon=tIcon
        self.touchedId=tId

        -- if isTouchedSoldier==true then
            local function startMove()
                self:beginSwitch()
            end
            local callFuncS = CCCallFunc:create(startMove)
            local delayAction=CCDelayTime:create(1.0)
            local seq=CCSequence:createWithTwoActions(delayAction,callFuncS)
            self.touchedIcon:runAction(seq)
            self.movedType=1

        -- else
        --     self.movedType=3

        -- end

        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end

        if self.multTouch==false then
            if tIcon~=nil and tId~=0 and tId~=self.tankPos then
                self.tankPos=tId
                self:refreshUI()
            end
        end

        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
             do
                return
             end
        end

        -- if self.movedType==3 then
        --      do
        --         return
        --      end
        -- end

        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸

            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            if curPos.y>self.limitH then
                curPos.y=self.limitH
            elseif curPos.y<100 then
                curPos.y=100
            end
            if curPos.x>G_VisibleSizeWidth-100 then
                curPos.x=G_VisibleSizeWidth-100
            elseif curPos.x<100 then
                curPos.x=100
            end 
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if G_isIOS()==false then
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                    self.isMoved=false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<30 then
                    self.isMoved=false
                    do return end
                end
            end
            if self.movedType==1 then
                self.touchedIcon:stopAllActions()
                self.movedType=2
                self:setIconScale(self.touchedIcon,true)
                self.bgLayer:reorderChild(self.touchedIcon,800)
            end

            if self.movedType==2 then
                self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
                local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))
                self.touchedIcon:setPosition(tmpPos)
                self.firstOldPos=curPos
                self.isMoving=true

                
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        if self.touchArr[touch]~=nil then
           	self.touchArr[touch]=nil
           	local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false

           
            local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)

            local iconPos = nil

            local function endMove()
                -- self.touchedIcon:setScale(self.touchedScaleX)
                -- self.touchedIcon:setScale(self.touchedScaleY)
                -- self.touchedIcon:setOpacity(0)
                self:setIconScale(self.touchedIcon)
                self.bgLayer:reorderChild(self.touchedIcon,5)

                self.touchedIcon=nil
                self.touchedId=0
                self.movedType=0

            end

            if tIcon~=nil and tId~=0 and tId~=self.touchedId then
                -- local allArmorMatrix=armorMatrixVoApi:getAllArmorMatrix()
                -- if allArmorMatrix and SizeOfTable(allArmorMatrix)>0 then
                    local function refreshCalback( ... )
                        self.tankPos=tId

                        tIcon:setPosition(self.posTab[self.touchedId])
                        self:setIconScale(tIcon)
                        self.iconTab[self.touchedId]=tIcon
                        self.iconTab[tId]=self.touchedIcon

                        tIcon:setTag(self.touchedId)
                        self.touchedIcon:setTag(tId)

                        iconPos=self.posTab[tId]

                    

                        self.touchedIcon:setPosition(iconPos)
                        self:setIconScale(self.touchedIcon)
                        endMove()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_change_success"),30)

                        for i=1,6 do
                            if self.iconTab and self.iconTab[i] then
                                local sp=tolua.cast(self.iconTab[i],"CCSprite")
                                if sp then
                                    tolua.cast(self.btnBkgSpTb[i]:getChildByTag(101),"CCSprite"):setVisible(self.tankPos==i)
                                    tolua.cast(sp:getChildByTag(101),"CCSprite"):setVisible(self.tankPos==i)
                                end
                            end
                        end
                    end
                    local line,line2,armors=self.tankPos,tId
                    local isEmpty1=armorMatrixVoApi:isEmptyByPos(line)
                    local isEmpty2=armorMatrixVoApi:isEmptyByPos(line2)
                    -- print("isEmpty1,isEmpty2",isEmpty1,isEmpty2)
                    if isEmpty1==true and isEmpty2==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_change_empty"),30)
                    else
                        armorMatrixVoApi:armorAssembly(line,line2,armors,refreshCalback)
                    end
                -- else
                --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_empty"),30)
                -- end
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
                self:setIconScale(self.touchedIcon)
            else
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
                endMove()
            end
        else

            if self.touchedIcon~=nil and self.touchedId~=0 and (self.movedType==1)then
                -- local tankPos=self.touchedId
                -- self.tankPos=tankPos
                -- self:refreshUI()
                -- -- self:touchConfig(self.touchedId)
            elseif self.touchedIcon~=nil and self.touchedId~=0 and self.movedType==2 then
                -- self.touchedIcon:setOpacity(0)
                self:setIconScale(self.touchedIcon)
                self.bgLayer:reorderChild(self.touchedIcon,5)
            end
            self.touchedIcon:stopAllActions()
            self.movedType=0
        end
    else

        if self.touchedIcon then
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            -- self.touchedIcon:setOpacity(0)
            self:setIconScale(self.touchedIcon)
            self.bgLayer:reorderChild(self.touchedIcon,5)
        end

        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0

        -- if self.movedIcon then
        --     local tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
        --      if tempSp then
        --         tempSp:setOpacity(255)
        --     end
        --     self.movedIcon=nil
        --     self.movedId=0
        -- end
        self.touchArr=nil
        self.touchArr={}
    end
end
function armorMatrixDialog:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0


    -- if isMoveEnd==true then
        for i=1,6 do


            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)

            if tRect:containsPoint(ccp(x,y))==true then

                return tempIcon,i--,isTouchedSoldier


            end
        end

    return tIcon,idx
end
function armorMatrixDialog:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            print("beginSwitch")
            self.movedType=2
            self:setIconScale(self.touchedIcon,true)
            self.bgLayer:reorderChild(self.touchedIcon,8)
        end
    end
end
function armorMatrixDialog:setIconScale(icon,isBig)
	if icon then
		if isBig==true then
			icon:setScale(1.2)
		else
			icon:setScale(1)
		end
	end
end

function armorMatrixDialog:refreshUI()
    -- local armors=armorMatrixVoApi:hasBetterTb(self.tankPos)
    for i=1,6 do
        local tag=2100+i
        local graySp=self.headerBg:getChildByTag(tag)
        if graySp then
            local function onClick( ... )
            end
            local amIcon=graySp:getChildByTag(tag)
            if amIcon then
                amIcon:removeFromParentAndCleanup(true)
                amIcon=nil
            end
            local mid,id,lv=armorMatrixVoApi:getEquipedData(self.tankPos,i)
            if mid and id and id~=0 then
                amIcon=armorMatrixVoApi:getArmorMatrixIcon(mid,100,100,onClick,lv)
                -- amIcon:setScale(90/amIcon:getContentSize().width)
                amIcon:setPosition(getCenterPoint(graySp))
                amIcon:setTag(tag)
                graySp:addChild(amIcon,1)
            end
        end

        self:resetAttribute(i)

        if self.iconTab and self.iconTab[i] then
            local sp=tolua.cast(self.iconTab[i],"CCSprite")
            if sp then
                tolua.cast(self.btnBkgSpTb[i]:getChildByTag(101),"CCSprite"):setVisible(self.tankPos==i)
                tolua.cast(sp:getChildByTag(101),"CCSprite"):setVisible(self.tankPos==i)
            end
        end
    end
    self:initSuit()
    if self.equippedNumLb then
        local equipedNum,equipedMaxNum=armorMatrixVoApi:getEquipedNum()
        self.equippedNumLb:setString(getlocal("armorMatrix_has_equipped",{equipedNum,equipedMaxNum}))
    end
    self:refresNewsTip()
end

function armorMatrixDialog:refresNewsTip()
    local armors=armorMatrixVoApi:hasBetterTb(self.tankPos)
    for i=1,6 do
        local tag=2100+i
        local graySp=self.headerBg:getChildByTag(tag)
        if graySp then
            local newsTip=graySp:getChildByTag(3100)
            if newsTip then
                if armors and armors[i]==1 then
                    newsTip:setVisible(true)
                else
                    newsTip:setVisible(false)
                end
            end
        end
    end
end

function armorMatrixDialog:refresNewsIcon()
    if self.newsIcon then
        local _,_,num1=armorMatrixVoApi:getRecruitCost(1,1)
        local _,_,num2=armorMatrixVoApi:getRecruitCost(2,1)
        if num1+num2>0 then
            self.newsIcon:setVisible(true)
            local lbNum=tolua.cast(self.newsIcon:getChildByTag(11),"CCLabelTTF")
            if lbNum then
                lbNum:setString(num1+num2)
            end

        else
            self.newsIcon:setVisible(false)
        end
    end
   

end

function armorMatrixDialog:tick()
    self:refresNewsIcon()
    
end

function armorMatrixDialog:dispose()
    self.equippedNumLb = nil
    self.newsIcon = nil
	self.tankPos=nil
    self.headerBg=nil
	self.clayer=nil
    G_rp("public/armorMatrix/armorMatrixImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/banbenImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/banbenImage.pvr.ccz")

    eventDispatcher:removeEventListener("armorMatrix.dialog.refresh",self.dialogListener)

    if G_getCache("hcgc_task_guid10")=="true" then
        hcgcGuide:toNextStep(10, 4, "hcgc_task_guid10")
    end
end




