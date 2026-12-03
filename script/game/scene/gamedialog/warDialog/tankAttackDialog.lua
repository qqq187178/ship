tankAttackDialog=commonDialog:new()

--param type: 要进攻的地点的类型  type==9:军团领地矿产采集 type=10:海域战争 type=100 国土争夺战（入侵军）103 欧米伽小队
--param isLandTab: 要进攻的地点的worldBaseVo
--param layerNum: 显示的层
--param rebelType: 进攻叛军时需要的参数，1是普通进攻，2是高级进攻
--params参数集：1.closeCallBack 2.aGatherTeamId=军团集结队伍id 3 atkNum=欧米伽小队进攻次数
function tankAttackDialog:new(type,isLandTab,layerNum,rebelType,seaWarFlag,params)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.leftBtn=nil
    nc.expandIdx={}
    nc.myLayerTab1=nil
    
    nc.playerTab2=nil
    nc.myLayerTab2=nil

    nc.playerTab3=nil
    nc.myLayerTab3=nil
    
    nc.layerNum=layerNum
    
    if type==6 or type==7 or type== 8 or type==9 or type==10 or type==100 then
        nc.attackType=0
    -- elseif type == 110 then
    --     nc.attackType=10
    else
        if CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_fleetArrive")==1 then
            nc.attackType=0
        else
            nc.attackType=1
        end
    end
    
    nc.isLandTab=isLandTab
    nc.addBtn=nil
    nc.isShowTank=1
    nc.rebelType=rebelType
    nc.seaWarFlag = seaWarFlag
    nc.params = params
    return nc
end

--设置或修改每个Tab页签
function tankAttackDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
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
function tankAttackDialog:initTableView()
    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
      end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    --self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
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
    self.myLayerTab3=self.playerTab3:init(self.layerNum)
    self.bgLayer:addChild(self.myLayerTab3);
    self.myLayerTab3:setPosition(ccp(999333,0))
    self.myLayerTab3:setVisible(false)
  
    if playerVoApi:getPlayerLevel()<=15 and newGuidMgr:isNewGuiding()==false then
       local function showTip()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("needFleet"),28,getCenterPoint(sceneGame))
        end
       local delayTime = CCDelayTime:create(0.5);
       local fc= CCCallFunc:create(showTip)
       local acArr=CCArray:create()
       acArr:addObject(delayTime)
       acArr:addObject(fc)
       local seq=CCSequence:create(acArr)
       self.bgLayer:runAction(seq)

    end

end
function tankAttackDialog:initTab1Layer()
    
    local tHeight = G_VisibleSize.height-250

    local fontSize = G_textFSize
    
    


    local function changeHandler(flag)
        self.isShowTank=flag+1
    end
    -- 攻击矿点
    G_addSelectTankLayer(G_FIGHT_TYPE_KD,self.myLayerTab1,self.layerNum,changeHandler,self.isLandTab)

    local isFirst=false
    
    local function touchFight1()
        local function touchFight()

            PlayEffect(audioCfg.mouseClick)

            if attackTankSoltVoApi:checkCanAttackSlot(true,self.layerNum+1)==false then
                self:close(false)
                do return end
            end
            
            if playerVoApi:getEnergy()==0 and self.isLandTab.type~=7 and self.isLandTab.type~=100 and self.isLandTab.type~=G_landType_alienMoster and self.isLandTab.type~=G_landType_fireLand and self.isLandTab.type~=G_landType_omegaTeam and self.seaWarFlag==nil and lType~=G_landType_infoStation_t1 and lType~=G_landType_infoStation_t2 and lType~=G_landType_infoStation_t4 then--攻打叛军不花费能量
                local function buyEnergy()
                    G_buyEnergy(self.layerNum+1)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
                do
                    return
                end
            end

            local isEableAttack=true
            local num=0;
            for k,v in pairs(tankVoApi:getTanksTbByType(2)) do
                if SizeOfTable(v)==0 then
                    num=num+1;
                end
            end
            if num==6 then
                isEableAttack=false
            end
            
            if isEableAttack==false then
               local function addFlicker()
                    if self.addBtn then
                        G_addFlickerByTimes(self.addBtn,4.2,4.2,getCenterPoint(self.addBtn),3)
                    end
               end
               smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needFleet"),nil,9,nil,addFlicker)
               do
                 return
               end
            end
            local function showSuccessTips()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptFleetSetSail",{self.isLandTab.x,self.isLandTab.y}),28)
                self:close()
            end
            local function serverAttack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if self.isLandTab.type==6 or self.seaWarFlag==1 then
                        G_removeSelfProtectHandler()
                    end

                    if self.isLandTab.type == G_landType_omegaTeam then
                        if self.params and self.params.closeCallBack then
                            self.params.closeCallBack()
                            -- 刷新进攻次数
                            
                            self:close()
                        end
                    end
                    showSuccessTips()
                elseif sData and sData.ret==-8511 then
                    local baseVo=worldBaseVoApi:getBaseVo(self.isLandTab.x,self.isLandTab.y)
                    print("~~~~~~~~进攻入侵军：", baseVo.type)
                    if baseVo.type == 100 then
                        baseVo.hp = 0
                        if worldScene.clayer~=nil then
                            worldScene:worldBaseTick()
                        end
                        worldBaseVoApi:removeBaseVo(baseVo.x,baseVo.y)
                    end
                end
            end

            -- 检测带兵量是否变化
            --G_checkTroopsChanged(self.layerNum+1)
            G_checkTroopsChanged(2,self.myLayerTab1,self.layerNum+1)

            if isFirst==false then
                isFirst=true
                local attTab=tankVoApi:getTanksTbByType(2)
                local targetid={self.isLandTab.x,self.isLandTab.y}
                -- local equipId = superEquipVoApi:getBattleEquip(2)
                local equipId = superEquipVoApi:getTmpEquip()
                local planePos=planeVoApi:getTmpEquip()
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                local territoryFlag = self.isLandTab.type==9 and 1 or nil
                if self.seaWarFlag then
                    territoryFlag = nil
                end
                local hTb
                if heroVoApi:isHaveTroops() then
                    hTb = heroVoApi:getMachiningHeroList(attTab)
                end

                local atTb
                if AITroopsFleetVoApi:isHaveAITroops() then
                    atTb = AITroopsFleetVoApi:getMatchAITroopsList(attTab)
                end

                if self.isLandTab.type == 100 then
                    --攻打入侵军
                    socketHelper:invaderStartBattle(self.isLandTab.oid,targetid,attTab,serverAttack,hTb,equipId,planePos,equipSkillStr,atTb)
                elseif self.isLandTab.type == G_landType_alienMoster then -- 异星巨兽
                    local function requestAttackBack()
                        showSuccessTips()
                    end
                    local times = 1
                    if self.params and self.params.atkTimes then
                        times = self.params.atkTimes
                    end
                    alienMonsterVoApi:requestAttack(requestAttackBack,self.layerNum+1,nil,targetid,self.isLandTab.oid,attTab,hTb,equipId,planePos,equipSkillStr,atTb,times)
                else
                    if G_checkAttackPosInvalid(targetid, self.isLandTab) == true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8407"),28)
                        do return end
                    end

                    local paramTb = {}
                    if self.isLandTab.type == G_landType_omegaTeam and self.params and self.params.atkNum then -- 欧米伽小队
                        paramTb["omgAttackNum"] = self.params.atkNum
                    end
                    if self.params and self.params.isdeadfight then
                        paramTb["isdeadfight"] = self.params.isdeadfight
                    end
                    if (self.isLandTab.type == G_landType_YbtzMonster or self.isLandTab.type == G_landType_YbtzBoss) and self.params then -- 佣兵挑战小怪 
                        if self.isLandTab.type == G_landType_YbtzMonster then
                            paramTb["help"] = self.params.help
                        end
                        paramTb["reqCmd"] = self.params.reqCmd
                    end
                    socketHelper:attackTroop(targetid,attTab,self.attackType,nil,serverAttack,hTb,nil,equipId,self.rebelType,self.isLandTab.type,territoryFlag,self.seaWarFlag,planePos,equipSkillStr,atTb,paramTb)
                end
            end 
        end
        if playerVoApi:ifProtected()==true and (self.isLandTab.type==6 or self.seaWarFlag==1) then
            local promptStr = getlocal("attack_warning")
            if self.seaWarFlag==1 then
                promptStr = getlocal("allianceDomain_war_attack_warning")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchFight,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
        else
            touchFight()
        end
        
    end
    --协防的方法
    local function helpPlayer()
        print("helpPlayer")
        --先判断舰队是不是满了
        local fleetsNums=Split(playerCfg.actionFleets,",")[playerVoApi:getVipLevel()+1] 
        if SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())>=tonumber(fleetsNums) then
            self:close(false);
            if(G_vipQueueOpen())then
                vipVoApi:showQueueFullDialog(6,self.layerNum+1)
            else
                local function callBack1()
                    local dlayerNum=3
                require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
                    local td=tankDefenseDialog:new(dlayerNum)
                    local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,dlayerNum)
                    td:tabClick(1)
                    sceneGame:addChild(dialog,dlayerNum)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,getlocal("dialog_title_prompt"),getlocal("city_info_fleetLimit"),nil,self.layerNum+1)
            end
            do
                return
            end
        
        end
        --判断体力
        if playerVoApi:getEnergy()==0 and self.seaWarFlag==nil then
            local function buyEnergy()
                G_buyEnergy(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
            do
                return
            end
        end
        --判断是否选择了舰队 没有的话 提示选择最大战力
        local isEableAttack=true
            local num=0;
            for k,v in pairs(tankVoApi:getTanksTbByType(2)) do
                if SizeOfTable(v)==0 then
                    num=num+1;
                end
            end
            if num==6 then
                isEableAttack=false
            end
            
        if isEableAttack==false then
           local function addFlicker()
                if self.addBtn then
                    G_addFlickerByTimes(self.addBtn,4.2,4.2,getCenterPoint(self.addBtn),3)
                end
           end
           smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needFleet"),nil,9,nil,addFlicker)
           do
             return
           end
        end
        --去协防
        local function serverAttack(fn,data)
            if base:checkServerData(data)==true then
                allianceVoApi:apointRefreshData(4)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptFleetSetSail",{self.isLandTab.x,self.isLandTab.y}),28)
                
                self:close()
            end
        end

        local attTab=tankVoApi:getTanksTbByType(2)
        local targetid={self.isLandTab.x,self.isLandTab.y}
        local isHelp=1
        local apc=0
        local alliance=allianceVoApi:getSelfAlliance()
        if alliance and alliance.ainfo and alliance.ainfo.a and alliance.ainfo.a[4] then
            apc=alliance.ainfo.a[4]
        end
        -- local equipId = superEquipVoApi:getBattleEquip(2)
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos=planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        -- local atTb={}
        -- if AITroopsFleetVoApi then
        --     atTb=AITroopsFleetVoApi:getAITroopsByType(2)
        -- end
        local atTb
        if AITroopsFleetVoApi:isHaveAITroops() then
            atTb = AITroopsFleetVoApi:getMatchAITroopsList(attTab)
        end
        if G_checkAttackPosInvalid(targetid, self.isLandTab) == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8407"),28)
            do return end
        end
        if heroVoApi:isHaveTroops() then
            local hTb = heroVoApi:getMachiningHeroList(attTab)
            socketHelper:attackTroop(targetid,attTab,self.attackType,isHelp,serverAttack,hTb,apc,equipId,self.rebelType,self.isLandTab.type,nil,self.seaWarFlag,planePos,equipSkillStr,atTb)
        else
            socketHelper:attackTroop(targetid,attTab,self.attackType,isHelp,serverAttack,nil,apc,equipId,self.rebelType,self.isLandTab.type,nil,self.seaWarFlag,planePos,equipSkillStr,atTb)
        end
    end
    
    local buttonName=getlocal("attackGo")
    local callBackFight=touchFight1
    --判断如果是自己军团成员 按钮和方法变成协防 ,并且不是军团领地
    if self.isLandTab.type~=9 and self.isLandTab.type~=100 and self.isLandTab.allianceName and allianceVoApi:isSameAlliance(self.isLandTab.allianceName) then
        buttonName=getlocal("city_info_doubleCover")
        callBackFight=helpPlayer
    elseif self.isLandTab.type==G_landType_acYxcb then
        buttonName=getlocal("acYxcb_helpBuild")
    end

    
    local fightItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,callBackFight,nil,buttonName,22)
    local fightMenu=CCMenu:createWithItem(fightItem);
    fightMenu:setPosition(ccp(520,G_troopsBtnY))
    fightMenu:setTouchPriority((-(self.layerNum-1)*20-6));
    self.myLayerTab1:addChild(fightMenu)

       
       
    local function touch1(tag,object)
    
    end
    local function touch2(tag,object)
        object=tolua.cast(object,"CCMenuItemToggle")
        if object:getSelectedIndex()==0 then
            object:setSelectedIndex(1)
            local function callBack1()
                self.attackType=0
                object:setSelectedIndex(0)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,getlocal("dialog_title_prompt"),getlocal("atkReturn"),nil,self.layerNum+1)

            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptFleetStateAttack"),28)

        else
            
            object:setSelectedIndex(0)
            local function callBack1()
                self.attackType=1
                object:setSelectedIndex(1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,getlocal("dialog_title_prompt"),getlocal("atkNoReturn"),nil,self.layerNum+1)
            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptFleetStateBack"),28)
            --self.attackType=1
        end
    
    end

    local posY = G_textY+10

    if self.isLandTab.type==0 then
        local menuItem1 = GetButtonItem("BtnRight.png","BtnRight_Down.png","BtnRight_Down.png",touch1,10,nil,nil)
        local menu1 = CCMenu:createWithItem(menuItem1);
        -- menu1:setPosition(ccp(120,80));
        menu1:setPosition(ccp(100,tHeight-530));
        menu1:setTouchPriority((-(self.layerNum-1)*20-2));
        self.myLayerTab1:addChild(menu1,3);
        self.attackType=0

    else
        local selectSp1 = CCSprite:createWithSpriteFrameName("IconAttackBtn.png");
        local selectSp2 = CCSprite:createWithSpriteFrameName("IconAttackBtn_Down.png");
        local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2);  --(90,80)

        local selectSp3 = CCSprite:createWithSpriteFrameName("IconOccupyBtn.png");
        local selectSp4 = CCSprite:createWithSpriteFrameName("IconOccupyBtn_Down.png");
        local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4);

        local m_menuToggleSmall = CCMenuItemToggle:create(menuItemSp1);
        m_menuToggleSmall:addSubItem(menuItemSp2)
        if self.attackType==1 then

            m_menuToggleSmall:setSelectedIndex(1)
        else
             m_menuToggleSmall:setEnabled(false)
            m_menuToggleSmall:setSelectedIndex(0)
        end
        m_menuToggleSmall:registerScriptTapHandler(touch2)

        local menuAllSmall=CCMenu:createWithItem(m_menuToggleSmall);
        -- menuAllSmall:setPosition(ccp(120,80));
        menuAllSmall:setPosition(ccp(100,posY));
        -- menuAllSmall:setPosition(ccp(100,tHeight-530));
        menuAllSmall:setTouchPriority((-(self.layerNum-1)*20-2));
        self.myLayerTab1:addChild(menuAllSmall,10);

        
        if allianceVoApi:getSelfAlliance() and self.isLandTab.allianceName== allianceVoApi:getSelfAlliance().name then
            menuAllSmall:setVisible(false)
        end
    end

    local targetLb=GetTTFLabelWrap(getlocal("targetPostion"),fontSize,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter);
    targetLb:setAnchorPoint(ccp(0,0.5));
    targetLb:setPosition(ccp(110+50,posY));
    self.myLayerTab1:addChild(targetLb,2);
    
    local xx=self.isLandTab.x
    local xLabel=GetTTFLabel("X".."   "..xx,fontSize+2)
    xLabel:setAnchorPoint(ccp(0,0.5))
    xLabel:setPosition(ccp(300+50,posY))
     self.myLayerTab1:addChild(xLabel)
     
     
    local yy=self.isLandTab.y
    local yLabel=GetTTFLabel("Y".."   "..yy,fontSize+2)
    yLabel:setAnchorPoint(ccp(0,0.5))
    yLabel:setPosition(ccp(420+50,posY))
     self.myLayerTab1:addChild(yLabel)
    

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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,2,self.isShowTank,self.myLayerTab1)
    end
    local formationItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,formationHandler,nil,getlocal("formation"),22)
    local formationMenu=CCMenu:createWithItem(formationItem)
    formationMenu:setPosition(ccp(120,G_troopsBtnY))
    formationMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.myLayerTab1:addChild(formationMenu)


    self.addBtn=nil

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankAttackDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
           return 1
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
        tmpSize=CCSizeMake(600,200)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
                   
        local cell=CCTableViewCell:new()
        cell:autorelease()
        return cell

   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function tankAttackDialog:tabClick(idx)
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

    elseif self.selectedTabIndex==1 then
        self.myLayerTab1:setVisible(false)
        self.myLayerTab1:setPosition(ccp(10000,0))
        
        self.myLayerTab2:setVisible(true)
        self.myLayerTab2:setPosition(ccp(0,0))

        self.myLayerTab3:setVisible(false)
        self.myLayerTab3:setPosition(ccp(99999,0))


    elseif self.selectedTabIndex==2 then
        self.myLayerTab1:setVisible(false)
        self.myLayerTab1:setPosition(ccp(10000,0))
        
        self.myLayerTab2:setVisible(false)
        self.myLayerTab2:setPosition(ccp(99999,0))

        self.myLayerTab3:setVisible(true)
        self.myLayerTab3:setPosition(ccp(0,0))
    
    end    
    
    self:againAssignmentTab()
    --self:resetForbidLayer()
end
--用户处理特殊需求,没有可以不写此方法
function tankAttackDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function tankAttackDialog:cellClick(idx)
    if self.selectedTabIndex==2 then
        return
    end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            --self.requires[idx-1000+1]:dispose()
            --self.requires[idx-1000+1]=nil
            --self.allCellsBtn[idx-1000+1]=nil
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end


function tankAttackDialog:tick()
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
        if self.myLayerTab1 then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.myLayerTab1:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(2)}))
            end
            -- 更新繁荣度带兵数量label
            local boomTroopsNumLb = tolua.cast(self.myLayerTab1:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
            -- 检测带兵量是否变化
            G_checkTroopsChanged(2,self.myLayerTab1,self.layerNum+1)
        end
    end
end


function tankAttackDialog:clearVar()

    self.tv:reloadData()

end
function tankAttackDialog:refreshTab3()
    self.repairTank=tankVoApi:getRepairTanks()
    self.myLayerTab3:removeFromParentAndCleanup(true)
    self:initTab3Layer()
    self.myLayerTab3:setVisible(true)
    self.myLayerTab3:setPosition(ccp(0,0))
    self.tv:reloadData()

end



function tankAttackDialog:dispose()
    -- 清理出征的超级装备
    superEquipVoApi:setBattleEquip(2,nil)
    planeVoApi:setBattleEquip(2,nil)
    self.isShowTank=1
    tankVoApi:clearTanksTbByType(2)
    heroVoApi:clearTroops()
    warAirShipTroopsVoApi:setTempAirShipId(2,nil)
    mechaTroopsVoApi:setTempMechaId(2,nil)

    self.playerTab2:dispose()
    self.playerTab3:dispose()
    self.seaWarFlag = nil
    self=nil
end

function tankAttackDialog:againAssignmentTab()


end




