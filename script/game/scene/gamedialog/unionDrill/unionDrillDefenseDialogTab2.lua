-- 联合军演 修理战损舰队
unionDrillDefenseDialogTab2={}
function unionDrillDefenseDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.repairTank={}
    self.repairTankCopy={}
    self.touchRepairSp2=nil

    spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
    spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
    return nc

end

function unionDrillDefenseDialogTab2:initTab3Layer()

    if self.bgLayer==nil then
        do return end
    end
    self.repairTankCopy=unionDrillVoApi:getNeedRepairFleets()
    self.myLayerTab3=CCLayer:create()
    self.bgLayer:addChild(self.myLayerTab3)
    
    local tHeight = G_VisibleSize.height-230
    local textSize=30
    if G_getCurChoseLanguage()=="ru" then
        textSize=23
    end
    local repairAllLb=GetTTFLabelWrap(getlocal("repairAll"),G_textSize,CCSizeMake(30*6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    repairAllLb:setAnchorPoint(ccp(0.5,0.5))
    repairAllLb:setPosition(ccp(110,tHeight))
    self.myLayerTab3:addChild(repairAllLb)
    
    local totalGlodCost=0
    local totalGemCost=0
    local totalNum = 0

    local gemDis,goldDis = unionDrillCfg.main.gemDiscount,unionDrillCfg.main.goldDiscount
    local gemCostNew,glodCostNew=0,0
    for k,v in pairs(self.repairTank) do
        local m_tankIndex=self.repairTank[k][1]
        local numTanks=self.repairTank[k][2]
        local glodCost=tonumber(tankCfg[m_tankIndex].glodCost)*numTanks
        local gemCost =math.ceil(tonumber(tankCfg[m_tankIndex].gemCost)*numTanks)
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

    totalGlodCost=FormatNumber(tonumber(totalGlodCost))

    local totalGlodCost2,totalGemCost2=glodCostNew,gemCostNew
    
    local function serverRepair(fn,data)
        if base:checkServerData(data)==true then
            self:refreshTab3()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allDamageFleetRepairSuccess"),28)
        end
    end

    local function touchRepairByGem()   
        if totalNum==0 then
            do return end
        end
        if playerVoApi:getGems()>=totalGemCost2 then
            socketHelper:unionDrillRepairShip(serverRepair,unionDrillVoApi:getMyRoomId(),2,totalGemCost2)
        else
            local playerGems = playerVoApi:getGems()
            local num=tonumber(totalGemCost2)-playerGems
            local function buyGems()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{totalGemCost2,playerGems,num}),nil,self.layerNum+1)
        end

    end
    
    local function touchRepairByGold()
        if totalNum==0 then
            do return end
        end
        if playerVoApi:getGold()>=totalGlodCost2 then
            socketHelper:unionDrillRepairShip(serverRepair,unionDrillVoApi:getMyRoomId(),1,totalGlodCost2)
        else
            G_showBuyResDialog(self.layerNum, 5, totalGlodCost2)
        end
    end
    
    local capInSet = CCRect(34, 26, 2, 2)
    local touchRepairSp1=LuaCCScale9Sprite:createWithSpriteFrameName("TeamRepairBtn.png",capInSet,touchRepairByGem)
    touchRepairSp1:setContentSize(CCSizeMake(150,100))
    touchRepairSp1:setPosition(ccp(310,tHeight-10))
    touchRepairSp1:setIsSallow(true)
    touchRepairSp1:setTouchPriority((-(self.layerNum-1)*20-2))

    self.myLayerTab3:addChild(touchRepairSp1)
    
    self.touchRepairSp2=LuaCCScale9Sprite:createWithSpriteFrameName("TeamRepairBtn.png",capInSet,touchRepairByGold)
    self.touchRepairSp2:setContentSize(CCSizeMake(150,100))
    self.touchRepairSp2:setPosition(ccp(480,tHeight-10))
    self.myLayerTab3:addChild(self.touchRepairSp2)
    self.touchRepairSp2:setIsSallow(true)
    self.touchRepairSp2:setTouchPriority((-(self.layerNum-1)*20-2))
    
    local repairTextSize=23
    if G_getCurChoseLanguage()=="ru" then
        repairTextSize=21
    end
    
    local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setPosition(ccp(30,self.touchRepairSp2:getContentSize().height/2+15))
    touchRepairSp1:addChild(goldIcon)
    
    local price1Lb=GetTTFLabel(totalGemCost,26)
    price1Lb:setPosition(ccp(touchRepairSp1:getContentSize().width-30,self.touchRepairSp2:getContentSize().height/2+15))
    price1Lb:setAnchorPoint(ccp(1,0.5))
    touchRepairSp1:addChild(price1Lb)
    price1Lb:setColor(G_textColor2)

    if gemCostNew and gemCostNew > 0 and gemDis then
        local price12Lb=GetTTFLabel(gemCostNew,26)
        price12Lb:setPosition(ccp(price1Lb:getPositionX(),self.touchRepairSp2:getContentSize().height/2-15))
        price12Lb:setAnchorPoint(ccp(1,0.5))
        touchRepairSp1:addChild(price12Lb)
        price12Lb:setColor(G_PropertyColor21)

        goldIcon:setPosition(ccp(30,self.touchRepairSp2:getContentSize().height/2))
        price1Lb:setColor(G_ColorGray)

        local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(1,0.5))
        lineSp:setPosition(ccp(price1Lb:getPositionX()+5,price1Lb:getPositionY()))
        touchRepairSp1:addChild(lineSp)
        lineSp:setScaleX((price1Lb:getContentSize().width + 10)/lineSp:getContentSize().width) 
    else
        local repair1Lb=GetTTFLabel(getlocal("repairItem"),repairTextSize)
        repair1Lb:setPosition(ccp(self.touchRepairSp2:getContentSize().width/2,self.touchRepairSp2:getContentSize().height/2-20))
        touchRepairSp1:addChild(repair1Lb)
        repair1Lb:setColor(G_textColor2) 
    end
    
    local gemIcon=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
    gemIcon:setPosition(ccp(30,self.touchRepairSp2:getContentSize().height/2+15))
    self.touchRepairSp2:addChild(gemIcon)
    
    local price2Lb=GetTTFLabel(totalGlodCost,26)
    price2Lb:setPosition(ccp(self.touchRepairSp2:getContentSize().width-30,self.touchRepairSp2:getContentSize().height/2+15))
    price2Lb:setAnchorPoint(ccp(1,0.5))
    self.touchRepairSp2:addChild(price2Lb)
    price2Lb:setColor(G_textColor2)

    if glodCostNew and glodCostNew > 0 and goldDis then

        local price22Lb=GetTTFLabel(FormatNumber(glodCostNew),26)
        price22Lb:setPosition(ccp(price2Lb:getPositionX(),self.touchRepairSp2:getContentSize().height/2-15))
        price22Lb:setAnchorPoint(ccp(1,0.5))
        self.touchRepairSp2:addChild(price22Lb)
        price22Lb:setColor(G_PropertyColor21)

        gemIcon:setPosition(ccp(30,self.touchRepairSp2:getContentSize().height/2))
        price2Lb:setColor(G_ColorGray)

        local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(1,0.5))
        lineSp:setPosition(ccp(price2Lb:getPositionX()+5,price2Lb:getPositionY()))
        self.touchRepairSp2:addChild(lineSp)
        lineSp:setScaleX((price2Lb:getContentSize().width + 10)/lineSp:getContentSize().width)
    else
        local repair2Lb=GetTTFLabel(getlocal("repairItem"),repairTextSize)
        repair2Lb:setPosition(ccp(self.touchRepairSp2:getContentSize().width/2,self.touchRepairSp2:getContentSize().height/2-20))
        self.touchRepairSp2:addChild(repair2Lb)
        repair2Lb:setColor(G_textColor2)
    end
    
    if SizeOfTable(self.repairTankCopy)==0 then
        local noRepairLb=GetTTFLabel(getlocal("haveNoDamageFleet"),G_textSize)
        noRepairLb:setPosition(ccp(self.myLayerTab3:getContentSize().width/2,self.myLayerTab3:getContentSize().height/2-100))
        self.myLayerTab3:addChild(noRepairLb)
    end
    local noRepairLb1=GetTTFLabelWrap(getlocal("unionDrill_repairText"),G_textSize,CCSizeMake(25*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noRepairLb1:setPosition(ccp(self.myLayerTab3:getContentSize().width/2,100))
    self.myLayerTab3:addChild(noRepairLb1)
    noRepairLb1:setColor(G_weakWarningColor)
end

function unionDrillDefenseDialogTab2:init(layerNum)

    self.repairTank=unionDrillVoApi:getNeedRepairFleets()
    self.needRepairNum = SizeOfTable(self.repairTank)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:initTableView()
    self:initTab3Layer()
    
    return self.bgLayer
end

function unionDrillDefenseDialogTab2:initTableView()

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight=G_VisibleSize.height-85-260-110
    if self.onlyRepair == true then
        tvHeight = tvHeight + 75
    end
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,tvHeight),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30+110))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function unionDrillDefenseDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.needRepairNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(600,140)
        return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50)
       local capInSet = CCRect(20, 20, 10, 10)
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,function()end)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 140))
       backSprie:ignoreAnchorPointForPosition(false)
       backSprie:setAnchorPoint(ccp(0,0))
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority((-(self.layerNum-1)*20-2))
       cell:addChild(backSprie,1)
       local m_tankIndex=self.repairTank[idx+1][1]
       
       local spriteIcon = CCSprite:createWithSpriteFrameName(tankCfg[m_tankIndex].icon)
        spriteIcon:setAnchorPoint(ccp(0,0.5))
        spriteIcon:setScale(0.7)
        spriteIcon:setPosition(15,backSprie:getContentSize().height/2)
        cell:addChild(spriteIcon,2)
        
        local nameSize=G_t5
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            nameSize=22
        end
        local lbName=GetTTFLabelWrap(getlocal(tankCfg[m_tankIndex].name),nameSize,CCSizeMake(154, 100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lbName:setPosition(120+5,backSprie:getContentSize().height/2+30)
        lbName:setAnchorPoint(ccp(0,0.5))
        cell:addChild(lbName,2)
       
        local lbNum=GetTTFLabel(self.repairTank[idx+1][2],24)
        lbNum:setPosition(130,backSprie:getContentSize().height/2-30)
        lbNum:setAnchorPoint(ccp(0,0.5))
        cell:addChild(lbNum,2)
       
        local m_tankIndex=self.repairTank[idx+1][1]
        local numTanks=self.repairTank[idx+1][2]
        local glodCost
        local glodCost2=tonumber(tankCfg[m_tankIndex].glodCost)*numTanks
        --个人技能减少维修消耗
        local skillReduce=skillVoApi:getSkillAddPerById("s302")
        glodCost2=math.ceil(glodCost2*(1 - skillReduce))
        glodCost = FormatNumber(glodCost2)
        local gemCost =math.ceil(tonumber(tankCfg[m_tankIndex].gemCost)*numTanks)
    
        local glodCost3,gemCost3 = glodCost2,gemCost
        local glodCostNew,gemCostNew
        local gemDis = unionDrillCfg.main.gemDiscount
        local goldDis = unionDrillCfg.main.goldDiscount
        if goldDis then
            glodCostNew = math.ceil(glodCost3 * goldDis)
            glodCost3 = glodCostNew
        end

        if gemDis then
            gemCostNew = math.ceil(gemCost3 * gemDis)
            gemCost3 = gemCostNew
        end

        local function serverRepair(fn,data)
            if base:checkServerData(data)==true then
                self:refreshTab3()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("damageFleetRepairSuccess",{getlocal(tankCfg[m_tankIndex].name)}),28)
            end
        end

        local function touchRepairByGem()
            if self.tv:getIsScrolled()==true then
                do return end
            end
            if playerVoApi:getGems()>=gemCost3 then
                socketHelper:unionDrillRepairShip(serverRepair,unionDrillVoApi:getMyRoomId(),2,gemCost3,m_tankIndex,numTanks)
            else
                local playerGems = playerVoApi:getGems()
                local num=gemCost3-playerGems
                local function buyGems()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{gemCost3,playerGems,num}),nil,self.layerNum+1)
            end
        end
        
        local function touchRepairByGold()
            if self.tv:getIsScrolled()==true then
                do return end
            end
            if playerVoApi:getGold()>=glodCost3 then
                socketHelper:unionDrillRepairShip(serverRepair,unionDrillVoApi:getMyRoomId(),1,glodCost3,m_tankIndex,numTanks)
            else
                G_showBuyResDialog(self.layerNum, 5, glodCost3)
            end
        end

        local capInSetRepair = CCRect(34, 26, 2, 2)
        local touchRepairSp1=LuaCCScale9Sprite:createWithSpriteFrameName("TeamRepairBtn.png",capInSetRepair,touchRepairByGem)
        touchRepairSp1:setContentSize(CCSizeMake(130,80))
        touchRepairSp1:setPosition(ccp(350,backSprie:getContentSize().height/2))
        touchRepairSp1:setIsSallow(true)
        touchRepairSp1:setTouchPriority((-(self.layerNum-1)*20-2))

        cell:addChild(touchRepairSp1,2)
        
        local touchRepairSp2=LuaCCScale9Sprite:createWithSpriteFrameName("TeamRepairBtn.png",capInSetRepair,touchRepairByGold)
        touchRepairSp2:setContentSize(CCSizeMake(130,80))
        touchRepairSp2:setPosition(ccp(500,backSprie:getContentSize().height/2))
        cell:addChild(touchRepairSp2,2)
        touchRepairSp2:setIsSallow(true)
        touchRepairSp2:setTouchPriority((-(self.layerNum-1)*20-2))
        
        local repairTextSize=21
        if G_getCurChoseLanguage()=="ru" then
            repairTextSize=18
        end
        
        local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setPosition(ccp(20,touchRepairSp2:getContentSize().height/2+15))
        touchRepairSp1:addChild(goldIcon)

        local price1Lb=GetTTFLabel(gemCost,26)
        price1Lb:setPosition(ccp(touchRepairSp1:getContentSize().width-20,touchRepairSp2:getContentSize().height/2+15))
        price1Lb:setAnchorPoint(ccp(1,0.5))
        touchRepairSp1:addChild(price1Lb)
        price1Lb:setColor(G_textColor2)

        if gemCostNew then
            local price12Lb=GetTTFLabel(gemCostNew,26)
            price12Lb:setPosition(ccp(price1Lb:getPositionX(),touchRepairSp2:getContentSize().height/2-15))
            price12Lb:setAnchorPoint(ccp(1,0.5))
            touchRepairSp1:addChild(price12Lb)
            price12Lb:setColor(G_PropertyColor21)

            goldIcon:setPosition(ccp(20,touchRepairSp2:getContentSize().height/2))
            price1Lb:setColor(G_ColorGray)
            
            local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(1,0.5))
            lineSp:setPosition(ccp(price1Lb:getPositionX()+5,price1Lb:getPositionY()))
            touchRepairSp1:addChild(lineSp)
            lineSp:setScaleX((price1Lb:getContentSize().width + 10)/lineSp:getContentSize().width)
        else
            local repair1Lb=GetTTFLabel(getlocal("repairItem"),repairTextSize)
            repair1Lb:setPosition(ccp(touchRepairSp2:getContentSize().width/2,touchRepairSp2:getContentSize().height/2-18))
            touchRepairSp1:addChild(repair1Lb)
            repair1Lb:setColor(G_textColor2)
        end
        
        local gemIcon=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
        gemIcon:setPosition(ccp(20,touchRepairSp2:getContentSize().height/2+15))
        touchRepairSp2:addChild(gemIcon)
        
        local price2Lb=GetTTFLabel(glodCost,26)
        price2Lb:setPosition(ccp(touchRepairSp2:getContentSize().width-20,touchRepairSp2:getContentSize().height/2+15))
        price2Lb:setAnchorPoint(ccp(1,0.5))
        touchRepairSp2:addChild(price2Lb)
        price2Lb:setColor(G_textColor2)

        if glodCostNew then
            local price22Lb=GetTTFLabel(FormatNumber(glodCostNew),26)
            price22Lb:setPosition(ccp(price2Lb:getPositionX(),touchRepairSp2:getContentSize().height/2-15))
            price22Lb:setAnchorPoint(ccp(1,0.5))
            touchRepairSp2:addChild(price22Lb)
            price22Lb:setColor(G_PropertyColor21)

            gemIcon:setPosition(ccp(20,touchRepairSp2:getContentSize().height/2))
            price2Lb:setColor(G_ColorGray)
            
            local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(1,0.5))
            lineSp:setPosition(ccp(price2Lb:getPositionX()+5,price2Lb:getPositionY()))
            touchRepairSp2:addChild(lineSp)
            lineSp:setScaleX((price2Lb:getContentSize().width + 10)/lineSp:getContentSize().width)
        else
            local repair2Lb=GetTTFLabel(getlocal("repairItem"),repairTextSize)
            repair2Lb:setPosition(ccp(touchRepairSp2:getContentSize().width/2,touchRepairSp2:getContentSize().height/2-18))
            touchRepairSp2:addChild(repair2Lb)
            repair2Lb:setColor(G_textColor2)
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

function unionDrillDefenseDialogTab2:tick()
    
    local repairTankTb=unionDrillVoApi:getNeedRepairFleets()
    local isSame=true
    for k,v in pairs(repairTankTb) do
        if self.repairTankCopy[k]==nil then
            isSame=false
            break
        else
            if self.repairTankCopy[k][1]~=v[1] or self.repairTankCopy[k][2]~=v[2] then
                isSame=false
                break
            end
        end
    end
    
    if isSame==false then
        self:refreshTab3()
    end
end

function unionDrillDefenseDialogTab2:refreshTab3()
    self.repairTank=unionDrillVoApi:getNeedRepairFleets()
    self.needRepairNum = SizeOfTable(self.repairTank)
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

--用户处理特殊需求,没有可以不写此方法
function unionDrillDefenseDialogTab2:doUserHandler()
end

function unionDrillDefenseDialogTab2:dispose()
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
    self.myLayerTab3=nil
    self.repairTank={}
    self.repairTank=nil
    self.tv=nil
end
