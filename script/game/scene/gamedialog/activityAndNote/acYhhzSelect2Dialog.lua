acYhhzSelect2Dialog = smallDialog:new()

function acYhhzSelect2Dialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function acYhhzSelect2Dialog:init(layerNum,callback,allTb,selTb)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.sIdx=1
    self.allTb=allTb
    self.tabTb={}
    self.curSelectNum=0--当前选择的数量
    self.sixTb={}--已经选择的徽章及其数量
    self.curSLbTb={}--当前页的所有徽章数量显示lab
    self.curSGouTb={}--当前页的所有徽章gou
    self.curSInfo={}--记录当前选择的2层索引

    for k1,v1 in pairs(allTb) do
        for k2,v2 in pairs(v1) do
            for k3,v3 in pairs(v2) do
                for k4,v4 in pairs(selTb) do
                    print(k1,k2,k3,k4,v3,fid,v4.fid)
                    if v3.fid==v4.fid then
                        if self.sixTb[k1]==nil then
                            self.sixTb[k1]={}
                        end
                        if self.sixTb[k1][k2]==nil then
                            self.sixTb[k1][k2]={}
                        end
                        if self.sixTb[k1][k2][k3]==nil then
                            self.sixTb[k1][k2][k3]=v4.num
                        end
                    end
                end
            end
        end
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 700)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_ryml_lb17"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local posY=self.bgSize.height-76
    local posTb={ ccp(80,posY), ccp(220,posY), ccp(360,posY), ccp(500,posY), }
    local colorTb={G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}
    local function clkHandler(a,b,tag)
        self:sliderHider()
        self.sIdx=tag
        self:updateUI()
    end
    for k1=1,4 do
        local btnPic2=LuaCCSprite:createWithSpriteFrameName("RankBtnTab_Down.png",clkHandler)
        btnPic2:setAnchorPoint(ccp(0.5,0.5))
        btnPic2:setPosition(posTb[k1])
        btnPic2:setTag(k1)
        btnPic2:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(btnPic2)

        local btnPic1=LuaCCSprite:createWithSpriteFrameName("RankBtnTab.png",clkHandler)
        btnPic1:setAnchorPoint(ccp(0.5,0.5))
        btnPic1:setPosition(posTb[k1])
        btnPic1:setTag(k1)
        btnPic1:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(btnPic1)

        local descLb = GetTTFLabelWrap(getlocal("serverCompetition_ship_color_"..k1),G_getLS(22,16),CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(posTb[k1])
        descLb:setColor(colorTb[k1])
        self.bgLayer:addChild(descLb) 

        self.tabTb[k1]={btnPic1,posTb[k1]}
        if k1==1 then
            btnPic1:setPosition(9999,0)
        end
    end

    local bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_bbb3.png",CCRect(1,1,1,1),function () end)
    bkg3:setContentSize(CCSizeMake(self.bgSize.width-10,self.bgSize.height-260))
    bkg3:setAnchorPoint(ccp(0,0))
    bkg3:setPosition(5,140)
    self.bgLayer:addChild(bkg3)

    local allTb=self.allTb[self.sIdx+1] or {}
    self.tvH=180*(#allTb)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-250),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,150)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    self:initSlider()

    local function sureFun()
        local callTb={}
        for k1,v1 in pairs(self.sixTb) do
            for k2,v2 in pairs(v1) do
                for k3,v3 in pairs(v2) do
                    if v3>0 then
                        local curTb=self.allTb[k1][k2][k3]
                        curTb.num=v3
                        table.insert(callTb,curTb)
                    end
                end
            end
        end

        if callback then
            callback(callTb)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-5);
    btn2:setPosition(ccp(self.bgSize.width*0.5,5))
    self.bgLayer:addChild(btn2)

    self:sliderHider()
end

function acYhhzSelect2Dialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgLayer:getContentSize().width,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acYhhzVoApi:getAcVo()
    local allTb=self.allTb[self.sIdx+1] or {}
    local sy=self.tvH
    for k1,v1 in pairs(allTb) do
        local titleSp=CCSprite:createWithSpriteFrameName("ac_yhhz_title_bkg1.png")
        titleSp:setAnchorPoint(ccp(0.5,1))
        titleSp:setPosition(self.bgSize.width*0.5,sy)
        cell:addChild(titleSp)

        local titleLb = GetTTFLabel(getlocal("medal_name_class"..k1),G_getLS(22,18))
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5+5)
        titleSp:addChild(titleLb)

        local function callBack2(handler,fn,idxs,cell)
            return self:eventHandler2(handler,fn,idxs,cell,rdTb,v1,k1)
        end
        local hd2= LuaEventHandler:createHandler(callBack2)
        local tv2=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(self.bgSize.width-30,130),nil)
        tv2:setAnchorPoint(ccp(0,0))
        tv2:setPosition(ccp(15,sy-180))
        cell:addChild(tv2)
        if #v1>4 then
            tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
            tv2:setMaxDisToBottomOrTop(120)
        end

        sy=sy-180
    end

    if sy==self.tvH then
        print("...s.......")
        local descLb = GetTTFLabelWrap(getlocal("ac_yhhz_lb8"),G_getLS(22,16),CCSizeMake(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(self.bgSize.width*0.5,sy-250)
        cell:addChild(descLb) 
    end
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acYhhzSelect2Dialog:eventHandler2(handler,fn,idx,cel,rdTb,cfg,ixs)
  if fn=="numberOfCellsInTableView" then
    return #cfg
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(120,130)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local item=cfg[idx+1]
    if self.sixTb[self.sIdx+1]==nil then
        self.sixTb[self.sIdx+1]={}
    end
    if self.sixTb[self.sIdx+1][ixs]==nil then
        self.sixTb[self.sIdx+1][ixs]={}
    end
    if self.sixTb[self.sIdx+1][ixs][idx+1]==nil then
        self.sixTb[self.sIdx+1][ixs][idx+1]=0
    end
    local sNum=self.sixTb[self.sIdx+1][ixs][idx+1]

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local function selectHalder()
        if checkTvScroll()==true then
            local allNum=0
            for k1,v1 in pairs(self.sixTb) do
                for k2,v2 in pairs(v1) do
                    for k3,v3 in pairs(v2) do
                        if v3>0 then
                            allNum=allNum+1
                        end
                    end
                end
            end
            local item=cfg[idx+1]
            local sNum=self.sixTb[self.sIdx+1][ixs][idx+1]
            -- print(allNum,sNum,self.sIdx+1,ixs,idx+1)
            if allNum>=6 and sNum==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yhhz_lb7"),30)
            else
                self:sliderShow()
                sNum=item.num
                self.curSInfo={ixs,idx+1}
                self.curSelectNum=sNum
                self.slider:setMinimumValue(0);
                self.slider:setMaximumValue( item.num )
                self.slider:setValue(sNum);
                self.hasLb:setString(getlocal("ac_redbagback_lb3",{sNum,item.num}))


                -- self.curSelectNum=count
                local six1=self.curSInfo[1]
                local six2=self.curSInfo[2]
                -- self.sixTb[self.sIdx+1][six1][six2]=count
                local showStr=getlocal("ac_redbagback_lb3",{sNum, self.slider:getMaximumValue()})
                self.curSLbTb[six1][six2]:setString(showStr)
                if sNum>0 then
                    self.curSGouTb[six1][six2]:setVisible(true)
                else
                    self.curSGouTb[six1][six2]:setVisible(false)
                end
                -- self.hasLb:setString(showStr)
            end
        end
    end
    local itemBkg=LuaCCSprite:createWithSpriteFrameName("ac_yhhz_item_bkg.png",selectHalder)
    itemBkg:setAnchorPoint(ccp(0.5,0))
    itemBkg:setPosition(60,30)
    itemBkg:setScale(0.8)
    itemBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(itemBkg)

    local icon,iconScale
    if item.eType=="mw" then
        icon=medalVoApi:getMedalIcon(item.fid,callFun,nil,true,true)
        iconScale=1
    else
        icon,iconScale=G_getItemIcon(item,100,false,self.layerNum+1,callFun)
    end
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(itemBkg:getContentSize().width*0.5,itemBkg:getContentSize().height*0.5)
    itemBkg:addChild(icon)

    local selLb=GetTTFLabel(getlocal("ac_redbagback_lb3",{sNum,item.num}),25)
    selLb:setAnchorPoint(ccp(0.5,0))
    selLb:setPosition(60,0)
    cell:addChild(selLb)
    if self.curSLbTb[ixs]==nil then
        self.curSLbTb[ixs]={}
    end
    self.curSLbTb[ixs][idx+1]=selLb

    local sbkg=CCSprite:createWithSpriteFrameName("ac_yhhz_gou_bkg.png")
    sbkg:setAnchorPoint(ccp(1,0))
    sbkg:setScale(1.5)
    sbkg:setPosition(icon:getContentSize().width-2,2)
    icon:addChild(sbkg)

    local sbkg=CCSprite:createWithSpriteFrameName("ac_yhhz_gou.png")
    sbkg:setAnchorPoint(ccp(1,0))
    -- sbkg:setScale(1.5)
    sbkg:setPosition(icon:getContentSize().width+5,2)
    icon:addChild(sbkg)
    if sNum==0 then
        sbkg:setVisible(false)
    end
    if self.curSGouTb[ixs]==nil then
        self.curSGouTb[ixs]={}
    end
    self.curSGouTb[ixs][idx+1]=sbkg

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acYhhzSelect2Dialog:initSlider()
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.hasLb and self.curSInfo and #self.curSInfo>0 then
            self.curSelectNum=count
            local six1=self.curSInfo[1]
            local six2=self.curSInfo[2]
            self.sixTb[self.sIdx+1][six1][six2]=count
            local showStr=getlocal("ac_redbagback_lb3",{count, self.slider:getMaximumValue()})
            self.curSLbTb[six1][six2]:setString(showStr)
            if count>0 then
                self.curSGouTb[six1][six2]:setVisible(true)
            else
                self.curSGouTb[six1][six2]:setVisible(false)
            end
            self.hasLb:setString(showStr)
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(0);
    slider:setMaximumValue( 0 );
    slider:setValue(0);
    slider:setPosition(ccp(self.bgSize.width*0.5,90))
    self.bgLayer:addChild(slider,2)
    self.slider=slider

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-15,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-30);
    self.minusSp=minusSp

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+15,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);
    self.addSp=addSp

    local hasLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{0,1}), G_getLS(25,18))
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(self.bgSize.width*0.5-20,slider:getPositionY()+35)
    self.bgLayer:addChild(hasLb)
    self.hasLb=hasLb

end

function acYhhzSelect2Dialog:updateUI()
    local allTb=self.allTb[self.sIdx+1] or {}
    self.tvH=0
    for k1,v1 in pairs(allTb) do
        self.tvH=self.tvH+180
    end
    -- local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- self.tv:recoverToRecordPoint(recordPoint)

    for k,v in pairs(self.tabTb) do
        if k==self.sIdx then
            self.tabTb[k][1]:setPosition(9999,0)
        else
            self.tabTb[k][1]:setPosition(self.tabTb[k][2])
        end
    end

    self.curSInfo={}
    self.curSelectNum=0
    self.slider:setValue(0);
    self.slider:setMinimumValue(0);
    self.slider:setMaximumValue( 0 )
    self.hasLb:setString(getlocal("ac_redbagback_lb3",{0,0}))
end

function acYhhzSelect2Dialog:sliderShow()
    self.slider:setVisible(true)
    self.minusSp:setVisible(true)
    self.addSp:setVisible(true)
    self.hasLb:setVisible(true)
end

function acYhhzSelect2Dialog:sliderHider()
    self.slider:setVisible(false)
    self.minusSp:setVisible(false)
    self.addSp:setVisible(false)
    self.hasLb:setVisible(false)
end