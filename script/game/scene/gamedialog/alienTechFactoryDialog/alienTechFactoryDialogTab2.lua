alienTechFactoryDialogTab2={}

function alienTechFactoryDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv=nil
    self.cellWidth=580
    self.normalHeight=100+20
    self.extendSpTag=113
    self.expandIdx={}
    self.expandHeight=936
    self.lineWidth=20
    self.noProduceLb=nil

    return nc
end

function alienTechFactoryDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function alienTechFactoryDialogTab2:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)


    self.noProduceLb=GetTTFLabelWrap(getlocal("alien_tech_empty_transform"),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noProduceLb:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2)
    self.noProduceLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(self.noProduceLb,2)
    -- self.noProduceLb:setColor(G_ColorGray)

    local canTransformTb=alienTechVoApi:getCanTransformTb(2,nil)
    if SizeOfTable(canTransformTb)>0 then
        self.noProduceLb:setVisible(false)
    else
        self.noProduceLb:setVisible(true)
    end
end

function alienTechFactoryDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local canTransformTb=alienTechVoApi:getCanTransformTb(2)
        local realCellNum = SizeOfTable(canTransformTb)
        local nullCellNum = 1 -- nullCellNum：空行的数量
        -- tv的显示区域必须铺满cell，展开时才不会出现位置错误
        if (self.bgLayer:getContentSize().height-205-realCellNum*self.normalHeight)>0 then
            nullCellNum = math.ceil((self.bgLayer:getContentSize().height-205-realCellNum*self.normalHeight)/self.normalHeight)
        end
        return realCellNum+nullCellNum
    elseif fn=="tableCellSizeForIndex" then
        if self.expandIdx and self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        else
            tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local canTransformTb=alienTechVoApi:getCanTransformTb(2)
        if idx >= SizeOfTable(canTransformTb) then
            do 
                return cell
            end
        end
        local tid=canTransformTb[idx+1][1]
        local techId=canTransformTb[idx+1][2]
        local id=(tonumber(tid) or tonumber(RemoveFirstChar(tid)))

        local expanded=false
        if self.expandIdx and self.expandIdx["k"..idx]~=nil then
            expanded=true
        end
        if expanded then
            cell:setContentSize(CCSizeMake(self.cellWidth, self.expandHeight))
        else
            cell:setContentSize(CCSizeMake(self.cellWidth, self.normalHeight))
        end
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);

        local function cellClick(hd,fn,idx)
            -- if self.tankResultLockTab[idx-1000+1]==0 then
                return self:cellClick(idx)
            -- end
        end
        local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
        headerSprie:setContentSize(CCSizeMake(self.cellWidth, self.normalHeight-4))
        headerSprie:ignoreAnchorPointForPosition(false);
        headerSprie:setAnchorPoint(ccp(0,0));
        headerSprie:setTag(1000+idx)
        headerSprie:setIsSallow(false)
        headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height));
        cell:addChild(headerSprie)

        
        if tankCfg[id].icon and tankCfg[id].icon~="" then
            local sprite = CCSprite:createWithSpriteFrameName(tankCfg[id].icon);
            sprite:setAnchorPoint(ccp(0,0.5));
            sprite:setPosition(10,headerSprie:getContentSize().height/2)
            sprite:setScale(0.5)
            headerSprie:addChild(sprite,2)
        end


        local str=getlocal(tankCfg[id].name)
        --打折活动是否开启
        if alienTechVoApi:isAcOpen() and alienTechVoApi:isInCanTransformTankIdTb(tid)  == true then
            local tLevel=alienTechVoApi:getTechLevel(techId)
            if tLevel and tLevel>0 then
                if alienTechVoApi:isAcOpen_noZhe() then
                    str = str .. getlocal("activity_TitaniumOfharvest_tab3_sale")
                end
            else
                str = str .." (".. getlocal("activity_luckyPoker_unlock")..")"
            end
        end

        local yOffset=0
        if G_isLongLanguage()==true then
            yOffset=10
        end

        local lbName=GetTTFLabelWrap(str,G_t11,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lbName:setPosition(90,headerSprie:getContentSize().height/2+22-yOffset)
        lbName:setAnchorPoint(ccp(0,0.5))
        headerSprie:addChild(lbName,2)
        -- lbName:setColor(G_ColorGreen)

        
        local curNum=tankVoApi:getTankCountByItemId(id) or 0
        str=getlocal("schedule_ship_num",{curNum})
        -- str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        local lbPoint=GetTTFLabelWrap(str,G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lbPoint:setPosition(90,headerSprie:getContentSize().height/2-22-yOffset)
        lbPoint:setAnchorPoint(ccp(0,0.5));
        headerSprie:addChild(lbPoint,2)

        --显示加减号
        local btn
        if expanded==false then
            btn=CCSprite:createWithSpriteFrameName("moreBtn.png")
        else
            btn=CCSprite:createWithSpriteFrameName("lessBtn.png")
        end
        btn:setAnchorPoint(ccp(0,0))
        btn:setPosition(ccp(headerSprie:getContentSize().width-10-btn:getContentSize().width,5))
        headerSprie:addChild(btn)
        btn:setTag(self.extendSpTag)


        if expanded==true then
            self:initExpand(idx,cell)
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


function alienTechFactoryDialogTab2:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)

        if self.expandIdx==nil then
            self.expandIdx={}
        end
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

function alienTechFactoryDialogTab2:initExpand(idx,cell)
    if cell then
        local canTransformTb=alienTechVoApi:getCanTransformTb(2)
        local tankId=canTransformTb[idx+1][1]
        local techId=canTransformTb[idx+1][2]
        local m_tankIndex=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))


        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function touchHander()
  
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touchHander)
        exBg:setAnchorPoint(ccp(0,0))
        exBg:setContentSize(CCSize(self.cellWidth,self.expandHeight-self.normalHeight-280-20+40))
        exBg:setPosition(ccp(0,180-40))
        exBg:setTag(2)
        cell:addChild(exBg)
        

        local spriteIcon = CCSprite:createWithSpriteFrameName(tankCfg[m_tankIndex].icon);
        spriteIcon:setAnchorPoint(ccp(0,0.5));
        spriteIcon:setScale(0.6)
        spriteIcon:setPosition(0,exBg:getContentSize().height+60)
        exBg:addChild(spriteIcon,2)

        local function touchInfo()
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/componet/tankInfoDialog"
            tankInfoDialog:create(exBg,m_tankIndex,self.layerNum+1)
        end

        local menuItemInfo = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchInfo,11,nil,nil)
        local menuInfo = CCMenu:createWithItem(menuItemInfo);
        menuInfo:setPosition(ccp(520,exBg:getContentSize().height+50));
        menuInfo:setTouchPriority(-(self.layerNum-1)*20-2);
        exBg:addChild(menuInfo,3);
        
        local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png");
        local iconScale= 50/lifeSp:getContentSize().width
        lifeSp:setAnchorPoint(ccp(0,0.5));
        lifeSp:setPosition(160,exBg:getContentSize().height+90)
        exBg:addChild(lifeSp,2)
        lifeSp:setScale(iconScale)
        
        local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png");
        attackSp:setAnchorPoint(ccp(0,0.5));
        attackSp:setPosition(320,exBg:getContentSize().height+90)
        exBg:addChild(attackSp,2)
        attackSp:setScale(iconScale)
        
        local typeStr = "pro_ship_attacktype_"..tankCfg[m_tankIndex].attackNum
        if tankCfg[m_tankIndex].weaponType and tonumber(tankCfg[m_tankIndex].weaponType) > 10 then
            typeStr ="pro_ship_attacktype_"..tankCfg[m_tankIndex].weaponType
        end
        local attackTypeSp = CCSprite:createWithSpriteFrameName(typeStr..".png");
        attackTypeSp:setAnchorPoint(ccp(0,0.5));
        attackTypeSp:setPosition(160,exBg:getContentSize().height+35)
        exBg:addChild(attackTypeSp,2)
        attackTypeSp:setScale(iconScale)
        
        local lifeLb=GetTTFLabel(tankCfg[m_tankIndex].life,G_t11)
        lifeLb:setAnchorPoint(ccp(0,0.5))
        lifeLb:setPosition(ccp(220,exBg:getContentSize().height+90))
        exBg:addChild(lifeLb)
        
        local attLb=GetTTFLabel(tankCfg[m_tankIndex].attack,G_t11)
        attLb:setAnchorPoint(ccp(0,0.5))
        attLb:setPosition(ccp(380,exBg:getContentSize().height+90))
        exBg:addChild(attLb)
        
        local attTypeLb=GetTTFLabelWrap(getlocal(typeStr),G_t11,CCSizeMake(24*10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        attTypeLb:setAnchorPoint(ccp(0,0.5))
        attTypeLb:setPosition(ccp(220,exBg:getContentSize().height+35))
        exBg:addChild(attTypeLb)
        
        
        local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
        bgSp:setAnchorPoint(ccp(0,0.5));
        bgSp:setPosition(0,-30);
        exBg:addChild(bgSp,1);
        

        local  sale = 1
        if alienTechVoApi:isAcOpen()==true and alienTechVoApi:isInCanTransformTankIdTb(tankId)  == true then
            local tLevel=alienTechVoApi:getTechLevel(techId)
            if tLevel and tLevel>0 then
                sale=alienTechVoApi:getZheNum()
            end
        end

        local container=exBg
        local addH=11
        -- local costReR4=tankCfg[m_tankIndex].alienUraniumConsume or 0
        local costReR1=tankCfg[m_tankIndex].upgradeMetalConsume*sale or 0
        local costReR2=tankCfg[m_tankIndex].upgradeOilConsume*sale or 0
        local costReR3=tankCfg[m_tankIndex].upgradeSiliconConsume*sale or 0
        local costReR4=tankCfg[m_tankIndex].upgradeUraniumConsume*sale or 0
        local costTank=tankCfg[m_tankIndex].upgradeShipConsume
        local costTankId=0
        local costTankNum=0
        local haveTankNum=0
        if costTank and costTank~="" then
            local cArr=Split(costTank,",")
            if cArr and SizeOfTable(cArr)>0 then
                costTankId=tonumber(cArr[1]) or 0
                costTankNum=tonumber(cArr[2]) or 0
            end
        end
        if costTankId and costTankId>0 then
            haveTankNum=tankVoApi:getTankCountByItemId(costTankId) or 0
        end

        local typeLb=GetTTFLabel(getlocal("resourceType"),G_t4)
        typeLb:setAnchorPoint(ccp(0.5,0.5))
        typeLb:setPosition(ccp(150,container:getContentSize().height-40+addH))
        container:addChild(typeLb)

        local resourceLb=GetTTFLabel(getlocal("resourceRequire"),G_t4)
        resourceLb:setAnchorPoint(ccp(0.5,0.5))
        resourceLb:setPosition(ccp(300,container:getContentSize().height-40+addH))
        container:addChild(resourceLb)

        local haveLb=GetTTFLabel(getlocal("resourceOwned"),G_t4)
        haveLb:setAnchorPoint(ccp(0.5,0.5))
        haveLb:setPosition(ccp(450,container:getContentSize().height-40+addH))
        container:addChild(haveLb)

        local tb={}
        local resNum1,resNum2,resNum3,resNum4=tonumber(costReR1),tonumber(costReR2),tonumber(costReR3),tonumber(costReR4)
        if resNum1 and resNum1>0 then
            local resItem={type=1,titleStr="metal",spName="resourse_normal_metal.png",num1=playerVoApi:getR1(),num2=resNum1}
            table.insert(tb,resItem)
        end
        if resNum2 and resNum2>0 then
            local resItem={type=2,titleStr="oil",spName="resourse_normal_oil.png",num1=playerVoApi:getR2(),num2=resNum2}
            table.insert(tb,resItem)
        end
        if resNum3 and resNum3>0 then
            local resItem={type=3,titleStr="silicon",spName="resourse_normal_silicon.png",num1=playerVoApi:getR3(),num2=resNum3}
            table.insert(tb,resItem)
        end
        if resNum4 and resNum4>0 then
            local resItem={type=4,titleStr="uranium",spName="resourse_normal_uranium.png",num1=playerVoApi:getR4(),num2=resNum4}
            table.insert(tb,resItem)
        end

        local upgradePropConsume=tankCfg[m_tankIndex].upgradePropConsume
        if upgradePropConsume~="" then
            for k,v in pairs(upgradePropConsume) do
                local pid=v[1]
                local num=v[2]
                if num and num>0 then
                    local name=propCfg[pid].name
                    local ptb={pid=pid,titleStr=name,spName=propCfg[pid].icon,num1=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid))),num2=tonumber(num)}
                    table.insert(tb,ptb)
                end
            end
        end
        if costTankId and costTankId>0 and costTankNum>0 then
            local tb3={titleStr=tankCfg[costTankId].name,spName=tankCfg[costTankId].icon,num1=haveTankNum,num2=costTankNum}
            table.insert(tb,tb3)
        end

        local function updateTbNum()
            for k,v in pairs(tb) do
              if v.type == 1 then
                v.num1=playerVoApi:getR1()
              elseif v.type == 2 then
                v.num1=playerVoApi:getR2()
              elseif v.type == 3 then
                v.num1=playerVoApi:getR3()
              elseif v.type == 4 then
                v.num1=playerVoApi:getR4()
              elseif v.pid then
                v.num1=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v.pid)))
              end
            end
        end

        addH=0
        local addy=70
        local spSize=50
        local countTb = {}

        local m_numLb=GetTTFLabel(" ",G_t11)
        m_numLb:setPosition(70,-30);
        container:addChild(m_numLb,2);


        local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            if m_numLb then
                m_numLb:setString(count)
            end
            if count>0 and countTb then
                for k,v in pairs(countTb) do
                    if v and v[1] then
                        v[1]:setString(FormatNumber(tb[k].num2*count))
                    end
                end
            end
        end
        local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
        local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
        local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
        slider:setTouchPriority(-(self.layerNum-1)*20-2);
        slider:setIsSallow(true);

        slider:setMinimumValue(0.0);

        slider:setMaximumValue(100.0);

        slider:setValue(0);
        slider:setPosition(ccp(355,-30))
        slider:setTag(99)
        container:addChild(slider,2)
        m_numLb:setString(math.floor(slider:getValue()))


        local function touchAdd()
            slider:setValue(slider:getValue()+1);
        end

        local function touchMinus()
            if slider:getValue()-1>0 then
                slider:setValue(slider:getValue()-1);
            end
        end

        local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
        addSp:setPosition(ccp(549,-30))
        container:addChild(addSp,1)
        addSp:setTouchPriority(-(self.layerNum-1)*20-3);

        local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
        minusSp:setPosition(ccp(157,-30))
        container:addChild(minusSp,1)
        minusSp:setTouchPriority(-(self.layerNum-1)*20-3);


        function touch1()
            PlayEffect(audioCfg.mouseClick)
            local tid=tonumber(tankCfg[m_tankIndex].sid)
            local nums=math.floor(tonumber(slider:getValue()))
            if tid and nums and techId then
                local  sale = 1
                if alienTechVoApi:isAcOpen()==true and alienTechVoApi:isInCanTransformTankIdTb(tankId)  == true then
                    local tLevel=alienTechVoApi:getTechLevel(techId)
                    if tLevel and tLevel>0 then
                        sale=alienTechVoApi:getZheNum()
                    end
                end
                local result=alienTechVoApi:getIsCanTransform(tid,nums,true,sale)
                if result==true then
                    local function alienAddtroopsCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData.data and sData.data.alien then
                                self:setTechData(sData.data.alien)
                            end
                            self:refresh()

                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_transform_success"),30)
                        end
                    end
                    socketHelper:alienAddtroops(techId,nums,"a"..tid,alienAddtroopsCallback)
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                end  
            end
        end
        local menuItem1 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,11,getlocal("startProduce"),28)
        local menu1 = CCMenu:createWithItem(menuItem1);
        menu1:setPosition(ccp(460,-93));
        menu1:setTouchPriority(-(self.layerNum-1)*20-2);
        container:addChild(menu1,3);

        local function refreshSlider()
            local isTankEnough=true
            if costTankId and costTankId>0 and costTankNum>0 then
                if haveTankNum and haveTankNum<costTankNum then
                    isTankEnough=false
                end
            end
            
            local isPropEnough=true
            if upgradePropConsume~="" then
                for k,v in pairs(upgradePropConsume) do
                    local pid=v[1]
                    local num=v[2]
                    local hasPropNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
                    if hasPropNum<num then
                        isPropEnough=false
                    end
                end
            end
            if playerVoApi:getR1()>=tonumber(costReR1) and playerVoApi:getR2()>=tonumber(costReR2) and playerVoApi:getR3()>=tonumber(costReR3) and playerVoApi:getR4()>=tonumber(costReR4) and
                isTankEnough==true and isPropEnough==true then
        
                local tnum1=playerVoApi:getR1()/tonumber(costReR1)
                local num1 = math.floor(tnum1)
                local tnum2=playerVoApi:getR2()/tonumber(costReR2)
                local num2 = math.floor(tnum2)
                local tnum3=playerVoApi:getR3()/tonumber(costReR3)
                local num3 = math.floor(tnum3)
                local tnum4=playerVoApi:getR4()/tonumber(costReR4)
                local num4 = math.floor(tnum4)
                
                local num5 = haveTankNum
                
                local numTab = {num1,num2,num3,num4,num5}

                if upgradePropConsume~="" then
                    for k,v in pairs(upgradePropConsume) do
                        local pid=v[1]
                        local num=v[2]
                        local hasPropNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
                        table.insert(numTab,math.floor(hasPropNum/num))
                    end
                end

                table.sort(numTab,function(a,b) return a<b end)
                if numTab[1]>100 then
                   slider:setMaximumValue(100);
                else
                   slider:setMaximumValue(numTab[1]);
                end
                
                if numTab[1]==1 then
                    slider:setMinimumValue(1.0);
                    slider:setMaximumValue(1.0);
                else
                    slider:setMinimumValue(1.0);
                end
                
                slider:setValue(numTab[1]);
                menuItem1:setEnabled(true)
            else
                slider:setMaximumValue(0);
                menuItem1:setEnabled(false)
                menu1:setTag(199)
            end
        end

        local function refreshShow()
            updateTbNum()
            if self and countTb then
                for k,v in pairs(countTb) do
                    if v then
                        if v[2] then
                            v[2]:setString(FormatNumber(tb[k].num1))
                        end
                        if v[3] then
                            local framePic
                            if tb[k].num1>=tb[k].num2 then
                                framePic = "IconCheck.png"
                            else
                                framePic = "IconFault.png"
                            end
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(framePic)
                            if frame then
                                v[3]:setDisplayFrame(frame)
                            end
                        end
                        if v[4] then
                            if tb[k].type and tb[k].num1 < tb[k].num2 *  math.min(haveTankNum,100) then
                                v[4]:setVisible(true)
                                v[4]:setPositionX(525)
                            else
                                v[4]:setVisible(false)
                                v[4]:setPositionX(999999)
                            end
                        end
                    end
                end
            end
            refreshSlider()
        end

        for k,v in pairs(tb) do
            local resLb=GetTTFLabelWrap(getlocal(v.titleStr),G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            resLb:setAnchorPoint(ccp(0.5,0.5))
            resLb:setPosition(ccp(150,container:getContentSize().height-100+addH-(k-1)*addy))
            container:addChild(resLb)

            local resSp=CCSprite:createWithSpriteFrameName(v.spName)
            resSp:setAnchorPoint(ccp(0.5,0.5))
            resSp:setPosition(ccp(40,container:getContentSize().height-100+addH-(k-1)*addy))
            container:addChild(resSp)
            resSp:setScale(spSize/resSp:getContentSize().width)

            local needResLb=GetTTFLabel(FormatNumber(v.num2),G_t6)
            needResLb:setAnchorPoint(ccp(0.5,0.5))
            needResLb:setPosition(ccp(300,container:getContentSize().height-100+addH-(k-1)*addy))
            container:addChild(needResLb)

            local haveResLb=GetTTFLabel(FormatNumber(v.num1),G_t6)
            haveResLb:setAnchorPoint(ccp(0.5,0.5))
            haveResLb:setPosition(ccp(450,container:getContentSize().height-100+addH-(k-1)*addy))
            container:addChild(haveResLb)

            local checkSp;
            if v.num1>=v.num2 then
                checkSp=CCSprite:createWithSpriteFrameName("IconCheck.png")
            else
                checkSp=CCSprite:createWithSpriteFrameName("IconFault.png")
            end
            checkSp:setAnchorPoint(ccp(0.5,0.5))

            checkSp:setPosition(ccp(400,container:getContentSize().height-100+addH-(k-1)*addy))

            container:addChild(checkSp)

            local needNum=v.num2 *  math.min(haveTankNum,100)
            local function callBack()
              G_showBuyResDialog(self.layerNum, v.type, needNum, refreshShow)
            end
            local addIcon=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",callBack)
            addIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            addIcon:setAnchorPoint(ccp(0.5,0.5))
            addIcon:setPosition(ccp(525,checkSp:getPositionY()))
            container:addChild(addIcon)
            if v.type and v.num1 < needNum then
                addIcon:setVisible(true)
            else
                addIcon:setVisible(false)
                addIcon:setPositionX(999999)
            end

            countTb[k]={needResLb,haveResLb,checkSp,addIcon}
        end

        refreshSlider()
    end
end

function alienTechFactoryDialogTab2:refresh(idx,cell)
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        -- self:refreshCellExpand(idx,cell)

        if self.noProduceLb then
            local canTransformTb=alienTechVoApi:getCanTransformTb(2)
            if SizeOfTable(canTransformTb)>0 then
                self.noProduceLb:setVisible(false)
            else
                self.noProduceLb:setVisible(true)
            end
        end
    end 
end

function alienTechFactoryDialogTab2:tick()

end

function alienTechFactoryDialogTab2:dispose()
    self.tv=nil
    self.expandIdx={}
    self.noProduceLb=nil
    self.isShowSpeical =nil
end







