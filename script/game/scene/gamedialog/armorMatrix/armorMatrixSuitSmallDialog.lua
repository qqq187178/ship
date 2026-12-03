armorMatrixSuitSmallDialog=smallDialog:new()

function armorMatrixSuitSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function armorMatrixSuitSmallDialog:init(layerNum,tankPos)
    self.layerNum=layerNum
    self.tankPos=tankPos
    local suitTb=armorMatrixVoApi:getMatrixSuit(tankPos)
    -- local cfg=armorMatrixVoApi:getCfgByMid(mid)
    -- if tankPos==nil or index==nil then
    --     isShowBtn=false
    -- end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,680
    if armorMatrixVoApi:checkArmorShopOpen()==true then
        bgWidth,bgHeight=550,740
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


    local posy=self.bgLayer:getContentSize().height-23
    local titleLb = GetTTFLabel(getlocal("armorMatrix_suit_active"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,posy))
    self.bgLayer:addChild(titleLb,1)

    -- local function cellClick(hd,fn,idx)
    -- end
    -- local capInSet = CCRect(20, 20, 10, 10)
    -- local isShowSuitBg=false
    -- if suitTb and suitTb[2] and suitTb[2].quality and suitTb[2].num and suitTb[2].value and suitTb[2].value>0 then
    --     isShowSuitBg=true
    --     local suitBg2=LuaCCScale9Sprite:createWithSpriteFrameName("amBuffBorder.png",CCRect(56, 34, 2, 2),cellClick)
    --     if armorMatrixVoApi:checkArmorShopOpen()==true then
    --         suitBg2:setContentSize(CCSizeMake(310+40,270))
    --     else
    --         suitBg2:setContentSize(CCSizeMake(310+40,210))
    --     end
    --     suitBg2:ignoreAnchorPointForPosition(false)
    --     suitBg2:setAnchorPoint(ccp(0.5,1))
    --     suitBg2:setIsSallow(false)
    --     suitBg2:setTouchPriority(-(self.layerNum-1)*20-1)
    --     suitBg2:setPosition(ccp(190,self.bgLayer:getContentSize().height-80))
    --     self.bgLayer:addChild(suitBg2,1)
    --     local lineSp = CCSprite:createWithSpriteFrameName("newUI_line5.png")
    --     lineSp:setRotation(90)
    --     lineSp:setPosition(ccp(suitBg2:getContentSize().width/2,suitBg2:getContentSize().height/2))
    --     lineSp:setScaleX((suitBg2:getContentSize().height-40)/lineSp:getContentSize().width)
    --     suitBg2:addChild(lineSp,1)
    -- end
    local fsize=G_getLS(22,18)
    local xtb=G_getIconSequencePosx(2,177,self.bgLayer:getContentSize().width/2,3)
    for i=1,3 do
        local suitBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(12, 12, 2, 2),function()end)
        if armorMatrixVoApi:checkArmorShopOpen()==true then
            suitBg:setContentSize(CCSizeMake(170,270))
        else
            suitBg:setContentSize(CCSizeMake(170,210))
        end
        suitBg:ignoreAnchorPointForPosition(false)
        suitBg:setAnchorPoint(ccp(0.5,1))
        suitBg:setIsSallow(false)
        suitBg:setTouchPriority(-(self.layerNum-1)*20-1)
        suitBg:setPosition(ccp(xtb[i],self.bgLayer:getContentSize().height-60))
        self.bgLayer:addChild(suitBg,1)
        if suitTb and suitTb[i] and suitTb[i].quality and suitTb[i].num then
            local quality,num,value,firstValue=suitTb[i].quality,suitTb[i].num,suitTb[i].value or 0,suitTb[i].value2 or 0

            --方阵特效效果提升x%（增加类）
            local resAdd=G_addBuff("b40") or 0
            value=value*(1+resAdd)
            value=math.ceil(value*10000)/10000

            firstValue=math.floor(firstValue*(1+resAdd))
            
            local isGray=false
            if value and value>0 then
            else
                isGray=true
            end
            local function onClick( ... )
            end
            local suitIcon=armorMatrixVoApi:getSuitIcon(quality,num,80,onClick,isGray)
            suitIcon:setPosition(ccp(suitBg:getContentSize().width/2,suitBg:getContentSize().height-65))
            suitBg:addChild(suitIcon,1)
            local lbpy = 50
            if armorMatrixVoApi:checkArmorShopOpen()==true then
                lbpy = 110
            end
            if value and value>0 then
                local allAttrLb=GetTTFLabelWrap(getlocal("armorMatrix_suit_all_attr"),fsize,CCSizeMake(suitBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                allAttrLb:setAnchorPoint(ccp(0.5,0))
                allAttrLb:setPosition(ccp(suitBg:getContentSize().width/2,lbpy+0))
                suitBg:addChild(allAttrLb,1)
                local attrLb=GetTTFLabel(getlocal("armorMatrix_suit_add_attr",{value*100}),fsize)
                attrLb:setAnchorPoint(ccp(0.5,1))
                attrLb:setPosition(ccp(suitBg:getContentSize().width/2,lbpy-0))        
                suitBg:addChild(attrLb,1)
                attrLb:setColor(G_ColorGreen)

                if armorMatrixVoApi:checkArmorShopOpen()==true then
                    lbpy = 50
                    local allAttrLb1=GetTTFLabelWrap(getlocal("player_boom_troops_name"),fsize,CCSizeMake(suitBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    allAttrLb1:setAnchorPoint(ccp(0.5,0))
                    allAttrLb1:setPosition(ccp(suitBg:getContentSize().width/2,lbpy+0))
                    suitBg:addChild(allAttrLb1,1)
                    local attrLb1=GetTTFLabel("+"..firstValue,fsize)
                    attrLb1:setAnchorPoint(ccp(0.5,1))
                    attrLb1:setPosition(ccp(suitBg:getContentSize().width/2,lbpy-0))        
                    suitBg:addChild(attrLb1,1)
                    attrLb1:setColor(G_ColorGreen)
                end
            else
                local unActiceLb=GetTTFLabelWrap(getlocal("not_activated"),fsize,CCSizeMake(suitBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                unActiceLb:setAnchorPoint(ccp(0.5,0.5))
                unActiceLb:setPosition(ccp(suitBg:getContentSize().width/2,lbpy))
                suitBg:addChild(unActiceLb,1)
                unActiceLb:setColor(G_ColorGray)
            end
        end
        -- if isShowSuitBg==true and (i==1 or i==2) then
        --     suitBg:setOpacity(0)
        -- end
    end
    
    if armorMatrixVoApi:checkArmorShopOpen()==true then
        posy=posy-370+55
    else
        posy=posy-290+55
    end
    local function cellClick1( ... )
    end
    local attrBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(12, 12, 2, 2),cellClick1)
    attrBg:setAnchorPoint(ccp(0.5,1))
    if armorMatrixVoApi:checkArmorShopOpen()==true then
        attrBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,295))
    else
        attrBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,325))
    end
    attrBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,posy))
    self.bgLayer:addChild(attrBg,1)
    
    if self.refreshData==nil then
        self.refreshData={}
    end
    local spacey=15
    local colorTb = {"white","green","blue","purple","orange","red"}
    local cellWidth,cellHeight=attrBg:getContentSize().width,0
    local descLb=GetTTFLabelWrap(getlocal("armorMatrix_suit_desc"),22,CCSizeMake(cellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    cellHeight=spacey+descLb:getContentSize().height+spacey*2
    local armorCfg=armorMatrixVoApi:getArmorCfg()

    for k = 3, #armorCfg.upgradeMaxLv, 1 do
        local v = armorCfg.matrixSuit[k]
        local quality=k
        if v then
            for kk,vv in pairs(v) do
                if vv then
                    local num,value,firstValue=kk,vv[1],vv[2] or 0
                    local valueStr=getlocal("armorMatrix_suit_value",{"<color"..colorTb[quality]..">"..getlocal("armorMatrix_color_new_"..quality),num,value*100})
                    if armorMatrixVoApi:checkArmorShopOpen()==true then
                        valueStr = getlocal("armorMatrix_suit_valueNew",{"<color"..colorTb[quality]..">"..getlocal("armorMatrix_color_new_"..quality),num,value*100,firstValue})
                    end
                    local suitLb,lbHeight=G_getRichTextLabel(valueStr,nil,22,370,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                    cellHeight=cellHeight+lbHeight+spacey
                end
            end
        end
    end
    -- for k,v in pairs(armorCfg.matrixSuit) do
        
    -- end

    local function tvCallBack(handler,fn,idx,cel)
        local strSize2 = G_getLS(22,20)
        local subPosX = 0
        if G_getCurChoseLanguage() == "ar" then
            subPosX = 35
        end
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local lby=cellHeight-spacey
            local descLb=GetTTFLabelWrap(getlocal("armorMatrix_suit_desc"),22,CCSizeMake(cellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(20,lby))
            cell:addChild(descLb,1)

            lby=lby-descLb:getContentSize().height-spacey
            local lineSprite = CCSprite:createWithSpriteFrameName("newUI_line4.png")
            lineSprite:setPosition(ccp(cellWidth/2-3,lby))
            cell:addChild(lineSprite,1)
            lineSprite:setScaleX((cellWidth-60)/lineSprite:getContentSize().width)

            lby=lby-spacey
            -- local effectLb=GetTTFLabelWrap(getlocal("armorMatrix_effect_list"),25,CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            -- effectLb:setAnchorPoint(ccp(0,1))
            -- effectLb:setPosition(ccp(20,lby))
            -- cell:addChild(effectLb,1) 
            local lbx=40
            local armorCfg=armorMatrixVoApi:getArmorCfg()

            for k = 3, #armorCfg.upgradeMaxLv, 1 do
                local v = armorCfg.matrixSuit[k]
                local quality=k
                if armorMatrixVoApi:checkArmorShopOpen()==true or k<5 then
                    if v then
                        for kk,vv in pairs(v) do
                            if vv then
                                local num,value,firstValue=kk,vv[1],vv[2] or 0

                                --方阵特效效果提升x%（增加类）
                                local resAdd=G_addBuff("b40") or 0
                                value=value*(1+resAdd)
                                value=math.ceil(value*10000)/10000

                                firstValue=math.floor(firstValue*(1+resAdd))

                                local valueStr=getlocal("armorMatrix_suit_value",{"<color"..colorTb[quality]..">"..getlocal("armorMatrix_color_new_"..quality),num,value*100})
                                if armorMatrixVoApi:checkArmorShopOpen()==true then
                                    valueStr = getlocal("armorMatrix_suit_valueNew",{"<color"..colorTb[quality]..">"..getlocal("armorMatrix_color_new_"..quality),num,value*100,firstValue})
                                end
                                local suitLb,lbHeight=G_getRichTextLabel(valueStr,nil,strSize2,420,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                                suitLb:setAnchorPoint(ccp(0,1))
                                suitLb:setPosition(ccp(lbx-subPosX,lby))
                                cell:addChild(suitLb,1)
                                lby=lby-lbHeight-spacey
                            end
                        end
                    end
                end
            end

            -- for k,v in pairs(armorCfg.matrixSuit) do
                
            -- end

            return cell
        elseif fn=="ccTouchBegan" then
            --isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            --isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,attrBg:getContentSize().height-40),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(15,posy-attrBg:getContentSize().height+35))
    self.bgLayer:addChild(self.refreshData.tableView,1)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    self:addForbidSp(self.bgLayer,self.bgSize,layerNum,true)


    local function onConfim()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local confimItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfim,nil,getlocal("ok"),22)
    local confimMenu=CCMenu:createWithItem(confimItem)
    confimMenu:setTouchPriority(-(layerNum-1)*20-4)
    confimMenu:setAnchorPoint(ccp(0.5,0.5))
    confimMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,60))
    self.bgLayer:addChild(confimMenu,1)


    local function touchLuaSpr()
        -- PlayEffect(audioCfg.mouseClick)
        -- self:close()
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

