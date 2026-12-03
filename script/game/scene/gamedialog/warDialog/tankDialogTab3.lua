tankDialogTab3={

}

function tankDialogTab3:new(onlyRepair)
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/acNewUI")
    G_ap("boatImage/mainUi/activity/acsuperEquipOff",1)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv=nil;
    self.bgLayer=nil;
    self.myLayerTab3=nil;
    self.repairTank={};
    self.repairTankCopy={};
    self.lbNum = {};
    
    self.layerNum=nil;
    self.enTime=nil;
    self.isGuide=nil;
    self.touchRepairSp2=nil
    self.onlyRepair = onlyRepair
    self.repairShipDisOpen = nil
    self.labordayState=true
    self.needRefresh = false
    return nc;

end

function tankDialogTab3:initTab3Layer()
    if self.bgLayer==nil then
        do return end
    end
    self.repairTankCopy=tankVoApi:getRepairTanks()
    self.myLayerTab3=CCLayer:create();
    self.bgLayer:addChild(self.myLayerTab3)

    local function nilFun()
        return
    end
    local bottomBg = G_addScale9Sp(self.myLayerTab3, ccp(0, -36), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 215), {anchorCcp=ccp(0,0),layerNum=self.layerNum,touchNum=5,callFun=nilFun} )
    local forbid = G_addScale9Sp(self.myLayerTab3, ccp(0, G_SH), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 150), {opacity=0,anchorCcp=ccp(0,1),layerNum=self.layerNum,touchNum=5,callFun=nilFun} )
    
    local tHeight = G_VisibleSize.height-230
    if self.onlyRepair == true then
        tHeight = tHeight + 75
    end
    
    local totalGlodCost=0
    local totalGemCost=0
    local totalNum = 0
    --旧版百服大礼修理舰船消耗减少100%
    -- local repairVate
    -- local vo = activityVoApi:getActivityVo("baifudali")
    -- if vo and activityVoApi:isStart(vo)==true then
    --     repairVate = vo.repairVate
    -- end

    local gemDis,goldDis
    local gemCostNew,glodCostNew=0,0
    local vo =dailyActivityVoApi:getActivityVo("repairShipDis")
    if vo and repairShipDisVoApi and repairShipDisVoApi:checkShopEffect() == true then
        gemDis = repairShipDisVoApi:getGemDis()
        goldDis = repairShipDisVoApi:getGoldDis()
        self.repairShipDisOpen = true
    end

    for k,v in pairs(self.repairTable) do
        local m_tankIndex=self.repairTable[k][1]
        local numTanks=self.repairTable[k][2]
        local glodCost=tonumber(tankCfg[m_tankIndex].glodCost)*numTanks
        local gemCost =math.ceil(tonumber(tankCfg[m_tankIndex].gemCost)*numTanks)
        -- if repairVate then
        --     glodCost = math.ceil(glodCost*(1-repairVate))
        --     gemCost = math.ceil(gemCost*(1-repairVate))
        -- end
        totalNum = totalNum+numTanks
        --角色技能，减少修坦克消耗
        local totalPercent1 = 0
        local skillReduce=skillVoApi:getSkillAddPerById("s302")
        if skillReduce and skillReduce > 0 then
            totalPercent1 = totalPercent1 + skillReduce
        end

        local totalPercent2 = 0
        local mechaControlAdd = mechaVoApi:getControlBuffValue(6)
        if mechaControlAdd and mechaControlAdd > 0 then
            totalPercent2 = totalPercent2 + mechaControlAdd
        end

        glodCost=math.ceil(glodCost*(1 - totalPercent1)/(1+totalPercent2))
        totalGlodCost=tonumber(totalGlodCost)+glodCost
        totalGemCost=totalGemCost+gemCost


        
        if gemDis then
            gemCostNew = gemCostNew + math.ceil(gemCost * gemDis)
        else
            gemCostNew = gemCostNew + gemCost
        end

        if goldDis then
            glodCostNew = glodCostNew + math.ceil(glodCost * goldDis)
        else
            glodCostNew = glodCostNew + glodCost
        end
    
    end

    --勇往直前活动, 稀土修理费用减少50%
    local vo=activityVoApi:getActivityVo("yongwangzhiqian")
    if vo and activityVoApi:isStart(vo) then
        totalGlodCost=totalGlodCost*vo.activeRes
        glodCostNew = glodCostNew*vo.activeRes
    end

    local vo=activityVoApi:getActivityVo("laborday")
    if vo and activityVoApi:isStart(vo) then
        totalGlodCost=totalGlodCost*(1-vo.upRate[5])
        glodCostNew = glodCostNew*(1-vo.upRate[5])
    end

    totalGlodCost=FormatNumber(tonumber(totalGlodCost))

    
    local totalGlodCost2,totalGemCost2=glodCostNew,gemCostNew
    
    local function touchRepairByGem()   
        local function sureFun()
            if playerVoApi:getGems()>=totalGemCost2 then
        
                local function serverRepair(fn,data)
                   --local retTb=OBJDEF:decode(data)
                   if base:checkServerData(data)==true then
                       self:refreshRepaireTable()
                       self:refreshTab3()
                       smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allDamageFleetRepairSuccess"),28)
                       
                     end
                end
                local param = tankDialogTab3:processRepaireTable(self.repairTable)
               socketHelper:repairTanks(2,param,serverRepair)
           else
               local playerGems = playerVoApi:getGems()
               local num=tonumber(totalGemCost2)-playerGems
               local function buyGems()
                 vipVoApi:showRechargeDialog(self.layerNum+1)
               end
               smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{totalGemCost2,playerGems,num}),nil,self.layerNum+1)
               -- smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("repairNoMoney"),nil,self.layerNum+1)            
           end
        end
        if totalNum==0 then
            do
                return
            end
        end
        self:removeGuied()
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("yh_hint_repairCostGem",{totalGemCost2}),nil,self.layerNum+1)

    end
    
    local function touchRepairByGold()
        if totalNum==0 then
            do
                return
            end
        end
        self:removeGuied()
        if playerVoApi:getGold()>=totalGlodCost2 then
        
             local function serverRepair(fn,data)
                --local retTb=OBJDEF:decode(data)
                if base:checkServerData(data)==true then
                    self:refreshRepaireTable()
                    self:refreshTab3()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allDamageFleetRepairSuccess"),28)
                    
                  end
             end
             local param = tankDialogTab3:processRepaireTable(self.repairTable)
            socketHelper:repairTanks(1,param,serverRepair)
        else
            local function callBack()
                -- self:refreshTab3()
                self.price2Lb:setColor(G_attributeColor)
                if playerVoApi:getGold()<totalGlodCost2 then
                    self.price2Lb:setColor(G_notOwnedColor)
                end
            end
            G_showBuyResDialog(self.layerNum, 5, totalGlodCost2, callBack)
        end

    end
    
    local capInSet = CCRect(34, 26, 2, 2);
    local touchRepairSp1=LuaCCScale9Sprite:createWithSpriteFrameName("BtnRecharge.png",capInSet,touchRepairByGem)
    touchRepairSp1:setAnchorPoint(ccp(0,0))
    -- touchRepairSp1:setContentSize(CCSizeMake(150,100))
    touchRepairSp1:setPosition(ccp(20,83));
    touchRepairSp1:setIsSallow(true)
    touchRepairSp1:setTouchPriority((-(self.layerNum-1)*20-6))

    bottomBg:addChild(touchRepairSp1)
    
    self.touchRepairSp2=LuaCCScale9Sprite:createWithSpriteFrameName("BigBtnGreen.png",capInSet,touchRepairByGold)
    self.touchRepairSp2:setAnchorPoint(ccp(1,0))
    -- self.touchRepairSp2:setContentSize(CCSizeMake(150,100))
    self.touchRepairSp2:setPosition(ccp(G_getW(bottomBg)-20,83));
    bottomBg:addChild(self.touchRepairSp2)
    self.touchRepairSp2:setIsSallow(true)
    self.touchRepairSp2:setTouchPriority((-(self.layerNum-1)*20-6))
    
    
    local repairTextSize=23
    if G_getCurChoseLanguage()=="ru" then
        repairTextSize=21
    end
    
    if self.isGuide~=nil then
            local scale1=(self.touchRepairSp2:getContentSize().width+20)/40
     local scale2=(self.touchRepairSp2:getContentSize().height+10)/80

        G_addFlicker(self.touchRepairSp2,scale1,scale1,ccp(self.touchRepairSp2:getContentSize().width/2,self.touchRepairSp2:getContentSize().height/2))
    end

    
    local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    goldIcon:setAnchorPoint(ccp(1,0.5))
    goldIcon:setPosition(ccp(G_getW(touchRepairSp1)/2-5,self.touchRepairSp2:getContentSize().height/2+50));
    touchRepairSp1:addChild(goldIcon)
    
    local price1Lb=GetTTFLabel(totalGemCost,26);
    price1Lb:setAnchorPoint(ccp(0,0.5));
    price1Lb:setPosition(ccp(G_getW(touchRepairSp1)/2+5,self.touchRepairSp2:getContentSize().height/2+50));
    touchRepairSp1:addChild(price1Lb)

    if gemCostNew and gemCostNew > 0 and gemDis then
        local price12Lb=GetTTFLabel(gemCostNew,26);
        price12Lb:setPosition(ccp(price1Lb:getPositionX()-10,self.touchRepairSp2:getContentSize().height/2+50))
        price12Lb:setAnchorPoint(ccp(1,0.5))
        touchRepairSp1:addChild(price12Lb)
        price12Lb:setColor(G_PropertyColor21)

        goldIcon:setPosition(ccp(50,self.touchRepairSp2:getContentSize().height/2+50))
        -- price1Lb:setPosition(ccp(price1Lb:getPositionX(),self.touchRepairSp2:getContentSize().height/2+15))
        price1Lb:setColor(G_ColorGray)

        local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0,0.5))
        lineSp:setPosition(ccp(price1Lb:getPositionX()+5,price1Lb:getPositionY()))
        touchRepairSp1:addChild(lineSp)
        -- lineSp:setColor(G_ColorRed)
        lineSp:setScaleX((price1Lb:getContentSize().width + 10)/lineSp:getContentSize().width) 
    end
    local repair1Lb=GetTTFLabelWrap(getlocal("yh_btn_repairItem1"),repairTextSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    repair1Lb:setPosition(ccp(self.touchRepairSp2:getContentSize().width/2,self.touchRepairSp2:getContentSize().height/2));
    touchRepairSp1:addChild(repair1Lb)


    
    local gemIcon=CCSprite:createWithSpriteFrameName("IconCrystal-.png");
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(ccp(G_getW(self.touchRepairSp2)/2-5,self.touchRepairSp2:getContentSize().height/2+50));
    self.touchRepairSp2:addChild(gemIcon)
    
    local price2Lb=GetTTFLabel(totalGlodCost,26);
    self.price2Lb = price2Lb
    --勇往直前活动, 稀土修理费用减少50%
    local vo=activityVoApi:getActivityVo("yongwangzhiqian")
    if vo and activityVoApi:isStart(vo) then
        price2Lb:setColor(G_ColorYellowPro)
    end
    local vo=activityVoApi:getActivityVo("laborday")
    if vo and activityVoApi:isStart(vo) then
        price2Lb:setColor(G_ColorYellowPro)
    end
    price2Lb:setPosition(ccp(G_getW(self.touchRepairSp2)/2+5,self.touchRepairSp2:getContentSize().height/2+50));
    price2Lb:setAnchorPoint(ccp(0,0.5));
    self.touchRepairSp2:addChild(price2Lb)


    if glodCostNew and glodCostNew > 0 and goldDis then
        -- print("~~~~~~~~全部稀土消耗： ", glodCostNew)
        local price22Lb=GetTTFLabel(FormatNumber(glodCostNew),26)
        price22Lb:setPosition(ccp(price2Lb:getPositionX()-10,self.touchRepairSp2:getContentSize().height/2+50))
        price22Lb:setAnchorPoint(ccp(1,0.5))
        self.touchRepairSp2:addChild(price22Lb)
        price22Lb:setColor(G_PropertyColor21)

        gemIcon:setPosition(ccp(30,self.touchRepairSp2:getContentSize().height/2+50))
        -- price2Lb:setPosition(ccp(price2Lb:getPositionX(),self.touchRepairSp2:getContentSize().height/2+15))
        price2Lb:setColor(G_ColorGray)

        local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0,0.5))
        lineSp:setPosition(ccp(price2Lb:getPositionX()+5,price2Lb:getPositionY()))
        self.touchRepairSp2:addChild(lineSp)
        -- lineSp:setColor(G_ColorRed)
        lineSp:setScaleX((price2Lb:getContentSize().width + 10)/lineSp:getContentSize().width)
    end

    local repair2Lb=GetTTFLabelWrap(getlocal("yh_btn_repairItem2"),repairTextSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    repair2Lb:setPosition(ccp(self.touchRepairSp2:getContentSize().width/2,self.touchRepairSp2:getContentSize().height/2));
    self.touchRepairSp2:addChild(repair2Lb)

    if playerVoApi:getGold()<totalGlodCost2 then
        price2Lb:setColor(G_notOwnedColor)
    end
    
    if SizeOfTable(tankVoApi:getRepairTanks())==0 then
        local noRepairLb=GetTTFLabel(getlocal("haveNoDamageFleet"),G_textSize);
        noRepairLb:setPosition(ccp(self.myLayerTab3:getContentSize().width/2,G_SH/2));
        self.myLayerTab3:addChild(noRepairLb,9)
        -- noRepairLb:setColor(G_ColorGray)
    end
    local noRepairLb1=GetTTFLabelWrap(getlocal("fleetRepairText"),G_getLS (G_textSize, 18),CCSizeMake(25*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    noRepairLb1:setPosition(ccp(self.myLayerTab3:getContentSize().width/2,28));
    self.myLayerTab3:addChild(noRepairLb1,9)
    noRepairLb1:setColor(G_weakWarningColor)

    require "luascript/script/config/gameconfig/fightCompensateCfg"
    if base.fightCompensateS == 1 then
        G_addInfoBtn(bottomBg, self.layerNum, ccp(G_getW(bottomBg)-5,G_getH(bottomBg)-5), 3, "fightCompensateinfo", {touchNum=6,anchorCcp=ccp(1,1),paramTb={{fightCompensateCfg.troopRate*100},{},{fightCompensateCfg.limit}}})
    end
end
function tankDialogTab3:removeGuied()
    G_removeFlicker(self.touchRepairSp2)
    self.isGuide=nil;
end
function tankDialogTab3:init(layerNum,isGuide)

    local vo=activityVoApi:getActivityVo("laborday")
    if vo and activityVoApi:isStart(vo) then
        self.labordayState=true
    else
        self.labordayState=false
    end
    self.isGuide=isGuide
    self.repairTank=tankVoApi:getRepairTanks()
    self.repairTable=tankVoApi:getRepairTanks()
    
    local function sortFunc(a,b)
        if tankCfg[a[1]].troopLevel and tankCfg[b[1]].troopLevel and tankCfg[a[1]].troopLevel > tankCfg[b[1]].troopLevel then
            return true
        end
        return false
    end
    table.sort(self.repairTank,sortFunc)
    table.sort(self.repairTable,sortFunc)
    -- USE_PRINT_R=1
    -- print_r(self.repairTank,"tanktank")
    
    self.bgLayer=CCLayer:create();
    self.layerNum=layerNum;
    self:initTableView();
    self:initTab3Layer()
    
    return self.bgLayer
end

function tankDialogTab3:initTableView()

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight=G_VisibleSize.height-150-170
    -- if self.onlyRepair == true then
    --     tvHeight = tvHeight + 75
    -- end
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,tvHeight),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,G_SH-150-tvHeight))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

end

function tankDialogTab3:processRepaireTable(param)
    local table = param
    local result = {}
    for k, v in pairs(table) do
        if v[2] ~= 0 then
            local key = "a"..v[1]
            result[key] = v[2]
        end
    end
    return result
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then

           return SizeOfTable(self.repairTank)
           
   elseif fn=="tableCellSizeForIndex" then
   
       local tmpSize
       tmpSize=CCSizeMake(600,150)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local capInSet = CCRect(10, 9, 1, 1);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end

       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_newCellBkg2.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 140))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority((-(self.layerNum-1)*20-2))
       cell:addChild(backSprie,1)
       local m_tankIndex=self.repairTank[idx+1][1]
       
       local spriteIcon = CCSprite:createWithSpriteFrameName(tankCfg[m_tankIndex].icon);
        spriteIcon:setAnchorPoint(ccp(0,0.5));
        spriteIcon:setScale(0.7)
        spriteIcon:setPosition(15,backSprie:getContentSize().height/2)
        backSprie:addChild(spriteIcon,2)
        
        local nameSize=G_t5
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            nameSize=22
        end
        local lbName=GetTTFLabelWrap(getlocal(tankCfg[m_tankIndex].name),nameSize,CCSizeMake(400, 100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
       lbName:setPosition(135,backSprie:getContentSize().height/2+30)
       lbName:setAnchorPoint(ccp(0,0.5));
       backSprie:addChild(lbName,2)
       
       --滑动条
       local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            if self.repairTable[idx+1] then
                self.repairTable[idx+1][2]=count     
            end
            self.needRefresh = true  
            if self.lbNum[idx+1] then
                self.lbNum[idx+1]:setString(count.."/"..self.repairTank[idx+1][2])
            end
            self:tick()
       end

       local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
       local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
       local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
       local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
       slider:setTouchPriority(-(self.layerNum-1)*20-3)
       slider:setIsSallow(true)
       self.slider = slider
       
       slider:setMinimumValue(0)
       
       slider:setMaximumValue(self.repairTank[idx+1][2])
       
       slider:setValue(self.repairTank[idx+1][2])
       slider:setPosition(ccp(300,40))
       backSprie:addChild(slider)

       local function resetSliderValue(valueNum)
            if valueNum and valueNum >= 0 and valueNum <= self.repairTank[idx+1][2] then
                slider:setValue(valueNum)
                if self.repairTable[idx+1] then
                    self.repairTable[idx+1][2]=valueNum
                end
            end
        end

       local function touchNumBg(object,name,tag)
            if self.repairTable[idx+1] and self.repairTable[idx+1][2] then
                local numLen = string.len(self.repairTable[idx+1][2])
                smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("yh_inputNum_desc"))
            end
        end

        local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(1,0.5))
        numBg:setTouchPriority(-(self.layerNum-1)*20-4)
        numBg:setPosition(G_getW(backSprie)-10,backSprie:getContentSize().height/2+30)
        backSprie:addChild(numBg)

        self.lbNum[idx+1]=GetTTFLabel(self.repairTank[idx+1][2].."/"..self.repairTank[idx+1][2],18)
       self.lbNum[idx+1]:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
       self.lbNum[idx+1]:setAnchorPoint(ccp(0.5,0.5));
       numBg:addChild(self.lbNum[idx+1],2)

       local function addOne()
            if self.repairTable[idx+1] and self.repairTable[idx+1][2] then
                resetSliderValue(self.repairTable[idx+1][2]+1)
            end
       end
       local function minOne()
            if self.repairTable[idx+1] and self.repairTable[idx+1][2] then
                resetSliderValue(self.repairTable[idx+1][2]-1)
            end
        end
        G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+20,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", addOne, {anchorCcp=ccp(0,0.5)})
        G_addBtn(slider, self.layerNum, ccp(-15,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", minOne, {anchorCcp=ccp(1,0.5)})
        local function setMax()
            resetSliderValue(self.repairTank[idx+1][2])
        end
        G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-10,15), getlocal("prop_use_max_num"), "newUI_btn2.png", "newUI_btn2.png", setMax, {anchorCcp=ccp(1,0),scale=0.8})
       
       return cell;   
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end


end

function tankDialogTab3:tick()

    local labordayState2=false
    local vo=activityVoApi:getActivityVo("laborday")
    if vo and activityVoApi:isStart(vo) then
        labordayState2=true
    else
        labordayState2=false
    end
    if self.labordayState~=labordayState2 then
        self.labordayState=labordayState2
        self:refreshTab3()
    end
    
    local repairTankTb=tankVoApi:getRepairTanks()
    local isSame=true;
    for k,v in pairs(repairTankTb) do
        if self.repairTankCopy[k]==nil then
            isSame=false;
            break;
        else
            if self.repairTankCopy[k][1]~=v[1] or self.repairTankCopy[k][2]~=v[2] then
            isSame=false;
            break;
            end
        end
        
    end

    local vo =dailyActivityVoApi:getActivityVo("repairShipDis")
    local isOpen = nil
    if vo and repairShipDisVoApi and repairShipDisVoApi:checkShopEffect() == true then
        isOpen = true
    end
    if self.repairShipDisOpen ~= isOpen then
        isSame = false
    end
    
    if isSame==false then
        self:refreshTab3()
    end
    if self.needRefresh == true then
        self:refreshSlider()
        self.needRefresh = false
    end
end

function tankDialogTab3:refreshRepaireTable()
    self.repairTank=tankVoApi:getRepairTanks()
    self.repairTable=tankVoApi:getRepairTanks()
    local function sortFunc(a,b)
        if tankCfg[a[1]].troopLevel and tankCfg[b[1]].troopLevel and tankCfg[a[1]].troopLevel > tankCfg[b[1]].troopLevel then
            return true
        end
        return false
    end
    table.sort(self.repairTable,sortFunc)
    table.sort(self.repairTank,sortFunc)
end

function tankDialogTab3:refreshTab3()

    if self == nil or self.bgLayer == nil then
        do return end
    end

    self.repairTank=tankVoApi:getRepairTanks()
    local function sortFunc(a,b)
        if tankCfg[a[1]].troopLevel and tankCfg[b[1]].troopLevel and tankCfg[a[1]].troopLevel > tankCfg[b[1]].troopLevel then
            return true
        end
        return false
    end
    table.sort(self.repairTank,sortFunc)
    if self.myLayerTab3~=nil and tolua.cast(self.myLayerTab3,"CCLayer") then
        self.myLayerTab3:removeFromParentAndCleanup(true)
        self.myLayerTab3=nil
    end
    self:initTab3Layer()
    if self.myLayerTab3 then
        self.myLayerTab3:setVisible(true)
        self.myLayerTab3:setPosition(ccp(0,0))
    end
    if self.tv then
        self.tv:reloadData()
    end

end

function tankDialogTab3:refreshSlider()

    if self == nil or self.bgLayer == nil then
        do return end
    end

    self.repairTank=tankVoApi:getRepairTanks()
    local function sortFunc(a,b)
        if tankCfg[a[1]].troopLevel and tankCfg[b[1]].troopLevel and tankCfg[a[1]].troopLevel > tankCfg[b[1]].troopLevel then
            return true
        end
        return false
    end
    table.sort(self.repairTank,sortFunc)
    if self.myLayerTab3~=nil and tolua.cast(self.myLayerTab3,"CCLayer") then
        self.myLayerTab3:removeFromParentAndCleanup(true)
        self.myLayerTab3=nil
    end
    self:initTab3Layer()
    if self.myLayerTab3 then
        self.myLayerTab3:setVisible(true)
        self.myLayerTab3:setPosition(ccp(0,0))
    end
end

--用户处理特殊需求,没有可以不写此方法
function tankDialogTab3:doUserHandler()

end

--点击了cell或cell上某个按钮
function tankDialogTab3:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end
function tankDialogTab3:dispose()
    self.needRefresh = false
    if self.bgLayer~=nil and tolua.cast(self.bgLayer,"CCLayer") then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
    self.myLayerTab3=nil;
    self.repairTank={};
    self.lbNum = {}
    self.repairTank=nil;
    self.tv=nil;
    self.layerNum=nil;
    self.onlyRepair=nil
    self.repairShipDisOpen = nil
    self.slider=nil
    self = nil
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/acNewUI")
end
