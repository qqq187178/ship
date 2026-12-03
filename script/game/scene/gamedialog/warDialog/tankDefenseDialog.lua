tankDefenseDialog=commonDialog:new()

function tankDefenseDialog:new(layerNum,isGuide,onlyRepair)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.myLayerTab1=nil
    
    self.playerTab2=nil
    self.myLayerTab2=nil

    self.playerTab3=nil
    self.myLayerTab3=nil
    
    self.layerNum=layerNum
    self.recordDefenseTanks={}
    self.isShowTank = 1
    
    for k,v in pairs(tankVoApi:getTemDefenseTanks()) do
        local tid=v[1]
        local num=v[2]
        tankVoApi:setTanksByType(1,k,tid,num)
    end

    self.heroTb=G_clone(heroVoApi:getDefHeroList())

    self.isGuide=isGuide
    self.onlyRepair = onlyRepair

    self.AITroopsTb=G_clone(AITroopsFleetVoApi:getAITroopsByType(1))
    return nc
end

--设置或修改每个Tab页签
function tankDefenseDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(120,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(520,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

--设置对话框里的tableView
function tankDefenseDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    --self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setTableViewTouchPriority(1)
    self.tv:setPosition(ccp(3000,30))
    --self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
    if self.onlyRepair == true then
        require "luascript/script/game/scene/gamedialog/warDialog/tankDialogTab3"
        self.playerTab1=tankDialogTab3:new(true)
        self.myLayerTab1=self.playerTab1:init(self.layerNum,self.isGuide)
        self.bgLayer:addChild(self.myLayerTab1);
        self.myLayerTab1:setPosition(ccp(0,0))

        self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
        self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 95))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
    else   
        self.myLayerTab1=CCLayer:create();
        self.bgLayer:addChild(self.myLayerTab1)

        self:initTab1Layer();
        
        require "luascript/script/game/scene/gamedialog/warDialog/tankDialogTab2"
        self.playerTab2=tankDialogTab2:new()
        self.myLayerTab2=self.playerTab2:init(self,1,self.layerNum)
        self.bgLayer:addChild(self.myLayerTab2);
        self.myLayerTab2:setPosition(ccp(999333,0))
        self.myLayerTab2:setVisible(false)
        
        require "luascript/script/game/scene/gamedialog/warDialog/tankDialogTab3"
        self.playerTab3=tankDialogTab3:new()
        self.myLayerTab3=self.playerTab3:init(self.layerNum,self.isGuide)
        self.bgLayer:addChild(self.myLayerTab3);
        self.myLayerTab3:setPosition(ccp(999333,0))
        self.myLayerTab3:setVisible(false) 
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(1)) do
        local tid=v[1]
        local num=v[2]
        self.recordDefenseTanks[k]={tid,num}
    end
end
function tankDefenseDialog:initTab1Layer()

    local function changeHandler(flag)
        self.isShowTank=flag+1
    end
    -- 主基地驻防界面
    G_addSelectTankLayer(1,self.myLayerTab1,self.layerNum,changeHandler)

    -- 部署提示
    local defPromptLb = GetTTFLabelWrap(getlocal("setFleet_des"),G_textFSize,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    defPromptLb:setAnchorPoint(ccp(0,0))
    defPromptLb:setPosition(ccp(30,G_textY))
    self.myLayerTab1:addChild(defPromptLb,2)
    -- 防守舰队提示
    local defLbNum = GetTTFLabelWrap(getlocal("showDefenceFleetText"),G_textFSize,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    defLbNum:setAnchorPoint(ccp(0,0))
    defLbNum:setPosition(ccp(30,G_textY+defPromptLb:getContentSize().height+5))
    self.myLayerTab1:addChild(defLbNum,2)

    -- 读取阵型
    local function formationHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function readCallback(tank,hero)
            -- G_updateSelectTankLayer(2,self.myLayerTab1,self.layerNum,self.isShowTank,tank,hero)
        end
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,1,self.isShowTank,self.myLayerTab1)
    end
    G_addBtn(self.myLayerTab1, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6})

    -- 部署阵型
    local function formationHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:arrangeTroops()
    end
    G_addBtn(self.myLayerTab1, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arrange_name"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankDefenseDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
           return 1
   elseif fn=="tableCellSizeForIndex" then
   
       local tmpSize
        tmpSize=CCSizeMake(600,140)
       return  tmpSize

   elseif fn=="tableCellAtIndex" then
       
        local cell=CCTableViewCell:new()
        cell:autorelease()
        return cell;

   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function tankDefenseDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(self.allTabs) do
             if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx

                self:doUserHandler()
                
                
             else
                v:setEnabled(true)
             end

        end
    if self.selectedTabIndex==0 then
        self.myLayerTab1:setVisible(true)
        self.myLayerTab1:setPosition(ccp(0,0))
        
        self.myLayerTab2:setVisible(false)
        self.myLayerTab2:setPosition(ccp(99999,0))

        self.myLayerTab3:setVisible(false)
        self.myLayerTab3:setPosition(ccp(99999,0))
   self.playerTab3:removeGuied()

    elseif self.selectedTabIndex==1 then
        self.myLayerTab1:setVisible(false)
        self.myLayerTab1:setPosition(ccp(10000,0))
        
        self.myLayerTab2:setVisible(true)
        self.myLayerTab2:setPosition(ccp(0,0))

        self.myLayerTab3:setVisible(false)
        self.myLayerTab3:setPosition(ccp(99999,0))
   self.playerTab3:removeGuied()


    elseif self.selectedTabIndex==2 then
        self.myLayerTab1:setVisible(false)
        self.myLayerTab1:setPosition(ccp(10000,0))
        
        self.myLayerTab2:setVisible(false)
        self.myLayerTab2:setPosition(ccp(99999,0))

        self.myLayerTab3:setVisible(true)
        self.myLayerTab3:setPosition(ccp(0,0))
    
    end
end

--用户处理特殊需求,没有可以不写此方法
function tankDefenseDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function tankDefenseDialog:cellClick(idx)
    if self.selectedTabIndex==2 then
        return
    end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end


function tankDefenseDialog:tick()
    if self.onlyRepair == true then
        local repairTanks=SizeOfTable(tankVoApi:getRepairTanks())
        if repairTanks>0 then
            self:setTipsVisibleByIdx(true,1,repairTanks)
        else
            self:setTipsVisibleByIdx(false,1)
        end
        self.playerTab1:tick()
    else
        local allSlots=SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())
        if allSlots>0 then
            self:setTipsVisibleByIdx(true,2,allSlots)
        else
            self:setTipsVisibleByIdx(false,2)
        end
        local repairTanks=SizeOfTable(tankVoApi:getRepairTanks())
        if repairTanks>0 then
            self:setTipsVisibleByIdx(true,3,repairTanks)
        else
            self:setTipsVisibleByIdx(false,3)
        end
        if self.selectedTabIndex==1 then
            self.playerTab2:tick()
        elseif self.selectedTabIndex==2 then
            self.playerTab3:tick()
        end
        if base.switchBoom==1 and base.boomTroops==1 then
            if G_isNull(self.myLayerTab1) == false then
                -- 总带兵量
                local totalTroopsNumLb = tolua.cast(self.myLayerTab1:getChildByTag(11055),"CCLabelTTF")
                if totalTroopsNumLb then
                    totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(1)}))
                end
                -- 繁荣度带兵量
                local boomTroopsNumLb = tolua.cast(self.myLayerTab1:getChildByTag(11056),"CCLabelTTF")
                if boomTroopsNumLb then
                    local boomTroops = boomVoApi:getTroopsAdd()
                    boomTroopsNumLb:setString("+"..boomTroops)
                end
                -- 检测带兵量是否变化
                G_checkTroopsChanged(1,self.myLayerTab1,self.layerNum+1)
            end
        end
    end
end


function tankDefenseDialog:clearVar()
    self.tv:reloadData()
end

function tankDefenseDialog:arrangeTroops()
    local isChange=self:isTroopsChanged()
    local defenseTab=tankVoApi:getTanksTbByType(1)
    local htb = heroVoApi:getMachiningHeroList(defenseTab)
    local aiTb=AITroopsFleetVoApi:getMatchAITroopsList(defenseTab)
    local airShipId=warAirShipTroopsVoApi:getTempAirShipId(1)
    local tipStr
    local hasTroops=heroVoApi:isHaveTroops()
    if hasTroops==false then
        htb=nil
    end
    if isChange==false then
        tipStr=getlocal("arrange_nochange_troops_tip")
    end
    if tipStr then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
    end

    if isChange==true then
        local function serverSetdefenseTroop(fn,data)

            if base:checkServerData(data)==true then
                if htb==nil then
                    htb={0,0,0,0,0,0}
                end
                heroVoApi:setDefHeroList(htb)

                AITroopsFleetVoApi:setAITroopsByType(1, aiTb)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arrange_troops_success"),30)

                for k,v in pairs(defenseTab) do
                    local tid=v[1]
                    local num=v[2]
                    self.recordDefenseTanks[k]={tid,num}
                end
                self.heroTb=G_clone(heroVoApi:getDefHeroList())
                local equipId = superEquipVoApi:getTmpEquip()
                superEquipVoApi:setBattleEquip(1,equipId)
                local planePos = planeVoApi:getTmpEquip()
                planeVoApi:setBattleEquip(1,planePos)
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(1,equipSkillStr)
                self.AITroopsTb=G_clone(AITroopsFleetVoApi:getAITroopsByType(1))
                GF_saveTemTroops(1)
            end
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos = planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local t1={fleetinfo=defenseTab,hero=htb,equip=equipId,plane=planePos,sequipSkill=equipSkillStr, at=aiTb}
        t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_FYBD)
        socketHelper:setdefenseTroop(t1,serverSetdefenseTroop)
    end
end

function tankDefenseDialog:close(hasAnim)
    local function closeHandler()
        if self.isCloseing==true then
            do return end
        end
        if self.isCloseing==false then
            self.isCloseing=true
        end

        if hasAnim==nil then
            hasAnim=true
        end
        base.allShowedCommonDialog=base.allShowedCommonDialog-1
        for k,v in pairs(base.commonDialogOpened_WeakTb) do
             if v==self then
                 table.remove(base.commonDialogOpened_WeakTb,k)
                 break
             end
        end
        if base.allShowedCommonDialog<0 then
            base.allShowedCommonDialog=0
        end
        local function realClose()
            return self:realClose()
        end
        if base.allShowedCommonDialog==0 and storyScene and storyScene.isShowed==false and battleScene and battleScene.isBattleing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setShow()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setShow()
                elseif sceneController.curIndex==2 then
                    worldScene:setShow()
                end
                mainUI:setShow()
            end
        end
        base:removeFromNeedRefresh(self) --停止刷新
        local time=0.3
        local fc= CCCallFunc:create(realClose)
        local moveTo=CCMoveTo:create((hasAnim==true and time or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fc)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
        -- realClose()
    end

    local isChange
    if self.onlyRepair == nil then
        isChange=self:isTroopsChanged()
    end
    
    if isChange==true then
        local function sureHandler()
            self:arrangeTroops()
            closeHandler()
        end
        local function cancelHandler()
            closeHandler()
        end
        -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("arrange_troops_change_tip"),nil,self.layerNum+1,nil,nil,cancelHandler)
        local sd=smallDialog:new()
        sd:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("arrange_troops_change_tip"),nil,self.layerNum+2,nil,nil,cancelHandler,nil,nil,nil,true)
    else
        closeHandler()
    end
end

function tankDefenseDialog:isTroopsChanged()
    local isChange=false
    local defenseTab=tankVoApi:getTanksTbByType(1)
    for k,v in pairs(defenseTab) do
        if v[1]~=self.recordDefenseTanks[k][1] or v[2]~=self.recordDefenseTanks[k][2] then
            isChange=true
        end
        if v[2]==0 then
            isChange=false
            break
        end
    end
    local htb=nil
    htb = heroVoApi:getMachiningHeroList(defenseTab)
    if htb~=nil then
        for k,v in pairs(htb) do
            if v~=self.heroTb[k] then
                isChange=true
                break
            end
        end
    end
    
    local isSameOther=GF_isChangeTroops(1)
    if isSameOther==false then
        isChange=true
    end

    return isChange
end

function tankDefenseDialog:dispose()

    self.isShowTank = 1
    
    if self.playerTab2 then
        self.playerTab2:dispose()
    end
    if self.playerTab3 then
        self.playerTab3:dispose()
    end
    if self.onlyRepair == nil then
        tankVoApi:clearTanksTbByType(1)
        heroVoApi:clearTroops()
    end

    if G_editLayer and G_editLayer[1] and G_editLayer[1].dispose then
        G_editLayer[1]:dispose()
    end

    self.onlyRepair = nil
    AITroopsFleetVoApi:clearAITroops()
    self.AITroopsTb=nil
    self=nil
end





