tankDialogTab2={

}

function tankDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv=nil;
    self.bgLayer=nil;
    self.tanksSlotTab={};
    self.tickSlotTab={};
    self.tickSlotBG={};
    self.layerNum=nil;
    self.enTime=nil;
    self.isfirstTime1=nil;
    self.isfirstTime2=nil;
    self.isfirstTime3=nil;
    self.noAtkLb=nil;
    self.sendBtn=nil;
    self.sendMenu=nil;
    self.type=nil;

    G_ap("public/acNewUI")

    return nc;

end

function tankDialogTab2:init(parent,type,layerNum)

    self.type=type;
    self.isfirstTime1=1;
    self.isfirstTime2=1;
    self.isfirstTime3=1;
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    self.bgLayer=CCLayer:create();
    self.layerNum=layerNum;
    self:initTableView();


    
    if type~=2 then
    
        self.noAtkLb=GetTTFLabelWrap(getlocal("jumpToWorld"),G_textSize,CCSizeMake(500, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        --self.noAtkLb=GetTTFLabel(getlocal("jumpToWorld"),25);
        self.noAtkLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2));
        -- self.noAtkLb:setColor(ccc3(144,144,144))
        self.bgLayer:addChild(self.noAtkLb)
        self.noAtkLb:setColor(G_textColor)
        
        local function sendHandler()
            --parent:close()
            for k,v in pairs(base.commonDialogOpened_WeakTb) do
                local dialog = base.commonDialogOpened_WeakTb[k]
                if dialog ~= nil then
                  dialog:close()
                end
              end
            mainUI:changeToWorld()
        end
        self.sendBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sendHandler,nil,getlocal("jumpButton"),G_midBtnSize)
        self.sendMenu=CCMenu:createWithItem(self.sendBtn)
        self.sendMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-200))
        self.sendMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(self.sendMenu,2)
        
        self.noAtkLb:setVisible(false)
        self.sendMenu:setVisible(false)

        if SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())>0 then
            self.noAtkLb:setVisible(false)
            self.sendMenu:setVisible(false)
        else
            self.noAtkLb:setVisible(true)
            self.sendMenu:setVisible(true)

        end
    end

    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})

    return self.bgLayer
end

function tankDialogTab2:refreshTvData()
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    self.tvNum = SizeOfTable(self.tanksSlotTab)
end

function tankDialogTab2:initTableView()

    self:refreshTvData()

    self.cellWidth = G_VisibleSize.width-18
    self.cellHeight = 130

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSize.width,G_VisibleSize.height-160),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(50)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
       return CCSizeMake(G_VisibleSize.width,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
            cell:autorelease()

            if self.tanksSlotTab == nil or self.tanksSlotTab[idx+1] == nil then
                return cell
            end

            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(5, 5, 2, 2),function()end)
            backSprie:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight-5))
            backSprie:ignoreAnchorPointForPosition(false);
            backSprie:setAnchorPoint(ccp(0.5,0.5));
            backSprie:setTag(1000+idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority((-(self.layerNum-1)*20-2))
            backSprie:setPosition(G_VisibleSize.width/2,self.cellHeight/2)
            cell:addChild(backSprie,1)

            local nameStr;
            local tType=self.tanksSlotTab[idx+1].type
            if self.tanksSlotTab[idx+1].type>0 and self.tanksSlotTab[idx+1].type<6 then
                nameStr=getlocal("world_island_"..self.tanksSlotTab[idx+1].type).." Lv."..self.tanksSlotTab[idx+1].level.."("..self.tanksSlotTab[idx+1].targetid[1]..","..self.tanksSlotTab[idx+1].targetid[2]..")"
                if G_getCurChoseLanguage()=="ar" then
                    nameStr=" Lv."..self.tanksSlotTab[idx+1].level.."("..self.tanksSlotTab[idx+1].targetid[1]..","..self.tanksSlotTab[idx+1].targetid[2]..")"..getlocal("world_island_"..self.tanksSlotTab[idx+1].type)
                end
            elseif(self.tanksSlotTab[idx+1].type==7)then
                nameStr=rebelVoApi:getRebelName(tonumber(self.tanksSlotTab[idx+1].level),self.tanksSlotTab[idx+1].rebelIndex)
            elseif(self.tanksSlotTab[idx+1].type==8)then
                nameStr=heroTrialVoApi:getAttackSoltName(tonumber(self.tanksSlotTab[idx+1].level)).." Lv."..self.tanksSlotTab[idx+1].level.."("..self.tanksSlotTab[idx+1].targetid[1]..","..self.tanksSlotTab[idx+1].targetid[2]..")"
                if G_getCurChoseLanguage()=="ar" then
                    nameStr=" Lv."..self.tanksSlotTab[idx+1].level.."("..self.tanksSlotTab[idx+1].targetid[1]..","..self.tanksSlotTab[idx+1].targetid[2]..")"..heroTrialVoApi:getAttackSoltName(tonumber(self.tanksSlotTab[idx+1].level))
                end
            elseif(self.tanksSlotTab[idx+1].type==9)then
                local slotVo=self.tanksSlotTab[idx+1]
                local islandName=attackTankSoltVoApi:getAttackLandName(slotVo)
                nameStr=islandName.." Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"
                if G_getCurChoseLanguage()=="ar" then
                    nameStr=" Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"..islandName
                end
            elseif(self.tanksSlotTab[idx+1].type==100)then
                nameStr=getlocal("invader_difficult2",{self.tanksSlotTab[idx+1].grade}).." "..invaderVoApi:getRobotNameStr(self.tanksSlotTab[idx+1].tName)
            elseif self.tanksSlotTab[idx+1].type==G_landType_alienMoster then
                nameStr = alienMonsterVoApi:getMonsterNameStr(self.tanksSlotTab[idx+1].level)
            elseif self.tanksSlotTab[idx+1].type==G_landType_omegaTeam then
                nameStr = omegaTeamVoApi:getOmegaTeamName()
            elseif tType==G_landType_infoStation_t1 or tType==G_landType_infoStation_t2 or tType==G_landType_infoStation_t4 then
                nameStr = infoStationVoApi:getMapNpcName(tType)
            else
                if self.tanksSlotTab[idx+1].targetid and self.tanksSlotTab[idx+1].targetid[1] and self.tanksSlotTab[idx+1].targetid[2] then
                    nameStr = "("..self.tanksSlotTab[idx+1].targetid[1]..","..self.tanksSlotTab[idx+1].targetid[2]..")"
                end
                if self.tanksSlotTab[idx+1].tName and self.tanksSlotTab[idx+1].level then
                    nameStr=self.tanksSlotTab[idx+1].tName.." Lv."..self.tanksSlotTab[idx+1].level
                elseif self.tanksSlotTab[idx+1].bs then
                    nameStr = getlocal("fleet_slot_state_back")
                end
            end
            
            local labName=GetTTFLabelWrap(nameStr,24,CCSizeMake(24*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            labName:setAnchorPoint(ccp(0,0.5))
            labName:setPosition(ccp(130,backSprie:getContentSize().height-35))
            backSprie:addChild(labName)
                        
            AddProgramTimer(backSprie,ccp(255,35),9,12,getlocal("attckarrivade"),"newUI_proBkg2.png","newUI_pro2.png",11)
            local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
            moneyTimerSprite.statusLb = labName
            self.tickSlotTab[idx+1]=moneyTimerSprite
            
            local cellTankSlot = self.tanksSlotTab[idx+1]
            -- 是否为海域争夺战队列
            local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
            local armyStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
            --判断如果不为采集满 并且不为协防已经到达那种 就显示正确的进度条
            if cellTankSlot.isGather~=3 and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 or armyStatus == armyGatherVoApi:getArriveCaptainStatus() then
                local lefttime,totaletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId)
                local per=(totaletime-lefttime)/totaletime*100
                moneyTimerSprite:setPercentage(per);
            end
            
            
            local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
            
            local iconSp;
            local infoBtnEnable = true
            if armyStatus and armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
                -- 集结图标
                iconSp = armyGatherVoApi:getSlotIconSp(cellTankSlot)
                iconSp:setScale(2)

                local statusStr, timeStr = armyGatherVoApi:getSlotStr(cellTankSlot, armyStatus)

                labName:setString(statusStr)
                lbPer:setString(timeStr)
                
                armyGatherVoApi:addSlotOperateBtn(armyStatus, cellTankSlot,backSprie,self.layerNum)

                if armyGatherVoApi:getPartnerWaitStatus() then
                    infoBtnEnable = false
                end
            --情况1 采集中的时候
            elseif cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
            
                iconSp=CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(self.tanksSlotTab[idx+1]))
                iconSp:setTag(100);
                local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[idx+1].slotId)

                local per=nowRes/maxRes*100
                moneyTimerSprite:setPercentage(per);
                if nowRes>=maxRes then
                   nowRes=maxRes
                end

                lbPer:setString(getlocal("stayForResource",{FormatNumber(nowRes),FormatNumber(maxRes)}))
                
                local function backTouch()

                    if self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                    end
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[idx+1].slotId)
                    if nowRes<maxRes then

                        local function backSure()

                            local function serverBack(fn,data)
                                --local retTb=OBJDEF:decode(data)
                                if base:checkServerData(data)==true then
                                    self.tickSlotBG={}
                                    self.tickSlotTab={}
                                    self.tanksSlotTab={}
                                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                    if self.tv then
                                        self.tv:reloadData()
                                   end
                                enemyVoApi:deleteEnemy(self.tanksSlotTab[idx+1].targetid[1],self.tanksSlotTab[idx+1].targetid[2])
                                    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[idx+1].targetid[1],y=self.tanksSlotTab[idx+1].targetid[2]}})
                                end
                             end

                            if self.tanksSlotTab and self.tanksSlotTab[idx+1] and self.tanksSlotTab[idx+1].slotId then
                                socketHelper:troopBack(self.tanksSlotTab[idx+1].slotId,serverBack)
                            end
                        end
                        
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backSure,getlocal("dialog_title_prompt"),getlocal("fleetStaying"),nil,self.layerNum+1)
                    else

                            local function serverBack(fn,data)
                                --local retTb=OBJDEF:decode(data)
                                if base:checkServerData(data)==true then
                                    self.tickSlotBG={}
                                    self.tickSlotTab={}
                                    self.tanksSlotTab={}
                                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                    self.tv:reloadData()		
                                    enemyVoApi:deleteEnemy(self.tanksSlotTab[idx+1].targetid[1],self.tanksSlotTab[idx+1].targetid[2])
                                    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[idx+1].targetid[1],y=self.tanksSlotTab[idx+1].targetid[2]}})
                                end
                             end
                            socketHelper:troopBack(self.tanksSlotTab[idx+1].slotId,serverBack)

                    end

                    
                end
                local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                local backMenu=CCMenu:createWithItem(backItem);
            backMenu:setPosition(ccp(backSprie:getContentSize().width-60,backSprie:getContentSize().height/2))
                backMenu:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(backMenu)
            --情况2 采集满的时候
            elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
                iconSp=CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(self.tanksSlotTab[idx+1]))
                iconSp:setTag(101);
                local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[idx+1].slotId)

                local per=100
                moneyTimerSprite:setPercentage(per);

                lbPer:setString(getlocal("stayForResource",{FormatNumber(maxRes),FormatNumber(maxRes)}))
                
                local function backTouch()
                
                    local function serverBack(fn,data)
                        --local retTb=OBJDEF:decode(data)
                        if base:checkServerData(data)==true then
                            self.tickSlotBG={}
                            self.tickSlotTab={}
                            self.tanksSlotTab={}
                            self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                            self.tv:reloadData()
							enemyVoApi:deleteEnemy(self.tanksSlotTab[idx+1].targetid[1],self.tanksSlotTab[idx+1].targetid[2])
                            eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[idx+1].targetid[1],y=self.tanksSlotTab[idx+1].targetid[2]}})
                        end
                     end
                    socketHelper:troopBack(self.tanksSlotTab[idx+1].slotId,serverBack)
                    
                end
                local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                local backMenu=CCMenu:createWithItem(backItem);
            backMenu:setPosition(ccp(backSprie:getContentSize().width-60,backSprie:getContentSize().height/2))
                backMenu:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(backMenu)
            --情况3 协防正在进行时
            elseif cellTankSlot.isHelp~=nil and cellTankSlot.bs==nil and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
                iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                iconSp:setTag(104)
                
                local function touch1()
                    if self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                    end
                
                    local function cronBack()
                        local function cronAttackCallBack(fn,data)
                              local retTb=G_Json.decode(tostring(data))
                              --OBJDEF:decode(data)
                              if base:checkServerData(data)==true then
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                        if open and vo.currentCost>0 and vo.rand>0 then
                                            local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                            vo:resetDiscountAndCost()
                                        end
                                    end
                                    for k,v in pairs(self.tickSlotTab) do
                                        v:removeFromParentAndCleanup(true)
                                        v=nil
                                    end
                                    self.tickSlotTab={}
                                    self.tanksSlotTab={}
                                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                    self.tv:reloadData()

                                    if base.heroSwitch==1 then
                                        --请求英雄数据
                                        local function heroGetlistHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then
                                                if base.he==1 and sData and sData.data and sData.data.equip and heroEquipVoApi then
                                                    heroEquipVoApi:formatData(sData.data.equip)
                                                    heroEquipVoApi.ifNeedSendRequest=true
                                                end
                                            end
                                        end
                                        socketHelper:heroGetlist(heroGetlistHandler)
                                    end
                                    --更新邮件
                                    --G_updateEmailList(2)
                              end
                        end
                        local cronidSend=self.tanksSlotTab[idx+1].slotId;
                        local targetSend=self.tanksSlotTab[idx+1].targetid;
                        local attackerSend=playerVoApi:getUid()

                        socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack);
                    end
                    
                    local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId)
                    
                    if leftTime>=0 then
                            local needGemsNum=TimeToGems(leftTime)
                            local needGems=getlocal("speedUp",{needGemsNum})
                         if needGemsNum>playerVoApi:getGems() then --金币不足
                            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
                         else
                            local addContent
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                if open and vo.speedup and vo.speedup["troop"] then
                                  local speedCfg = vo.speedup["troop"]
                                  addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                end
                            end
                            if addContent then
                                smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,self.layerNum+1)
                            else
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,self.layerNum+1)
                            end
                         end
                     end
                end
                
                local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                    local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(backSprie:getContentSize().width-60,backSprie:getContentSize().height/2));
                menu1:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(menu1,3);

                local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId))
                lbPer:setString(getlocal("attckarrivade",{time}))


            
            --情况4 协防已经达到的时候
            elseif (cellTankSlot.isGather==4 or cellTankSlot.isGather==5) and cellTankSlot.bs==nil then
                local strDefend=nil
                local iconPic = "ui22_slot_icon3.png"
                local iconScale = 1
                if cellTankSlot.isGather==4 then
                    strDefend=getlocal("standbying")
                elseif cellTankSlot.isGather==5 then
                    strDefend=getlocal("defensing")
                    if isDomainWarSlot==true then
                        iconScale = 1.4
                        if cellTankSlot.seaWarFlag==1 then
                            strDefend=getlocal("allianceDomain_war_slot_occupy")
                            iconPic = "ad_fleet_attack_icon.png"
                        else
                            strDefend=getlocal("allianceDomain_war_slot_status_2")
                            iconPic = "ad_fleet_defense_icon.png"
                        end
                    end
                end
                iconSp=CCSprite:createWithSpriteFrameName(iconPic)
                iconSp:setTag(105)
                iconSp:setScale(iconScale)
                local per=100
                moneyTimerSprite:setPercentage(per);
                
                lbPer:setString(strDefend)
                local function backTouch()
                    local function serverBack(fn,data)
                        --local retTb=OBJDEF:decode(data)
                        if base:checkServerData(data)==true then
                            self.tickSlotBG={}
                            self.tickSlotTab={}
                            self.tanksSlotTab={}
                            self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                            self.tv:reloadData()
							enemyVoApi:deleteEnemy(self.tanksSlotTab[idx+1].targetid[1],self.tanksSlotTab[idx+1].targetid[2])
                        end
                     end
                    if isDomainWarSlot==true then
                        local function sureToBackHandler()
                            socketHelper:cronAttackBackForDomain(serverBack,cellTankSlot.slotId,cellTankSlot.targetid)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToBackHandler,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_slot_back_prompt"),nil,self.layerNum+1)
                    else
                        socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                    end
                end
                local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                local backMenu=CCMenu:createWithItem(backItem);
            backMenu:setPosition(ccp(backSprie:getContentSize().width-60,backSprie:getContentSize().height/2))
                backMenu:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(backMenu)
            --情况5 返航的时候
            elseif self.tanksSlotTab[idx+1].bs~=nil then
                
                local function touch1()
                    if self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                    end
                
                    local function speedBack()
                        local function troopBackSpeedupCallBack(fn,data)
                              local retTb=G_Json.decode(tostring(data))
                              --OBJDEF:decode(data)
                              if base:checkServerData(data)==true then
                                   
                                    for k,v in pairs(self.tickSlotTab) do
                                        v:removeFromParentAndCleanup(true)
                                        v=nil
                                    end
                                    self.tickSlotBG={}
                                    self.tickSlotTab={}
                                    self.tanksSlotTab={}
                                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                    self.tv:reloadData()
                              end
                        end
                     if self.tanksSlotTab[idx+1]~=nil then
                            local cidSend=self.tanksSlotTab[idx+1].slotId;
                            socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack);
                     end
                    end
                    local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId)
                    
                    if leftTime>=0 then
                        if isDomainWarSlot==true then
                            allianceDomainVoApi:showSpeedUpSmallDialog(self.layerNum+1,6,cellTankSlot.slotId,function()end)
                        else
                            local needGemsNum=TimeToGems(leftTime)
                            local needGems=getlocal("speedUp",{needGemsNum})
                            if needGemsNum>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
                            else
                                local addContent
                                local vo =activityVoApi:getActivityVo("speedupdisc")
                                if vo and activityVoApi:isStart(vo) then
                                    local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                    if open and vo.speedup and vo.speedup["troop"] then
                                      local speedCfg = vo.speedup["troop"]
                                      addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                    end
                                end
                                if addContent then
                                    smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,self.layerNum+1)
                                else
                                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,nil,self.layerNum+1)
                                end
                            end
                        end        
                    end
                end
                
                local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                    local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(backSprie:getContentSize().width-60,backSprie:getContentSize().height/2));
                menu1:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(menu1,3);

                iconSp=CCSprite:createWithSpriteFrameName("IconReturn-.png")
                iconSp:setTag(102);
                local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId))
                lbPer:setString(getlocal("returnarrivade",{time}))
            --情况6 部队前行中
            else
                
                local function touch1()
                    if self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                    end
                
                    local function cronBack()
                        local function cronAttackCallBack(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret==true then
                                    if sData and sData.data and sData.data.gemCost then
                                        --print("~~~~~~~~~国土保卫战期间加速攻打入侵军花费的钻石：",sData.data.gemCost)
                                        local events = {invader_2={type=2,value=sData.data.gemCost}}
                                        statisticsHelper:behaviorEvents(events)
                                        statisticsHelper:behaviorEvents({},2,sData.data.gemCost,"invader_2")
                                    end
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                        if open and vo.currentCost>0 and vo.rand>0 then
                                            local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                            vo:resetDiscountAndCost()
                                        end
                                    end
                                
                                    for k,v in pairs(self.tickSlotTab) do
                                        if v then
                                            v:removeFromParentAndCleanup(true)
                                            v=nil
                                        end
                                    end
                                    self.tickSlotTab={}
                                    if(self.tanksSlotTab[idx+1].targetid[1] and self.tanksSlotTab[idx+1].targetid[2])then
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[idx+1].targetid[1],y=self.tanksSlotTab[idx+1].targetid[2]}})
                                    end
                                    self.tanksSlotTab={}
                                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                    self.tv:reloadData()
                                    if base.heroSwitch==1 then
                                        --请求英雄数据
                                        local function heroGetlistHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then
                                                if base.he==1 and sData and sData.data and sData.data.equip and heroEquipVoApi then
                                                    heroEquipVoApi:formatData(sData.data.equip)
                                                    heroEquipVoApi.ifNeedSendRequest=true
                                                end
                                            end
                                        end
                                        socketHelper:heroGetlist(heroGetlistHandler)
                                    end
                                    --更新邮件
                                    --G_updateEmailList(2)
                              end
                        end
                        if self.tanksSlotTab and self.tanksSlotTab[idx+1] then
                            local cronidSend=self.tanksSlotTab[idx+1].slotId;
                            local targetSend=self.tanksSlotTab[idx+1].targetid;
                            local attackerSend=playerVoApi:getUid()

                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack);
                            if invaderVoApi and invaderVoApi:isOpen() > 0 then
                                local events = {invader_1={type=1,value=1}}
                                statisticsHelper:behaviorEvents(events)
                                statisticsHelper:behaviorEvents({},1,1,"invader_1")
                            end
                        end
                    end
                    
                    local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId)
                    
                    if leftTime>=0 then
                        if isDomainWarSlot==true then
                            allianceDomainVoApi:showSpeedUpSmallDialog(self.layerNum+1,6,cellTankSlot.slotId,function()end)
                        else
                            local needGemsNum=TimeToGems(leftTime)
                            local needGems=getlocal("speedUp",{needGemsNum})
                            if needGemsNum>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
                            else
                                local addContent
                                local vo =activityVoApi:getActivityVo("speedupdisc")
                                if vo and activityVoApi:isStart(vo) then
                                    local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                    if open and vo.speedup and vo.speedup["troop"] then
                                      local speedCfg = vo.speedup["troop"]
                                      addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                    end
                                end
                                --国土保卫战期间buff(折扣取值没有区间)
                                if self.tanksSlotTab[idx+1].type  ==100 and invaderVoApi then
                                    local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_1)
                                    if buffEffected == true then
                                        if addContent then
                                            addContent = {addContent,getlocal("invader_buff_tip")}
                                        else
                                            local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_1)
                                            addContent = getlocal("invader_buff_discount",{math.ceil(needGemsNum*buffValueCfg)})
                                        end
                                    end
                                end
                                if addContent then
                                    smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,self.layerNum+1)
                                else
                                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,self.layerNum+1)
                                end
                            end
                        end
                    end
                end
                
                local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                    local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(backSprie:getContentSize().width-55,backSprie:getContentSize().height/2));
                menu1:setTouchPriority(-(self.layerNum-1)*20-2);
                backSprie:addChild(menu1,3);

                local time=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[idx+1].slotId)
                local lbPerStr = getlocal("attckarrivade",{GetTimeStr(time)})
                if time<=0 then
                    lbPerStr = getlocal("allianceDomain_war_fighting")
                end
                iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                iconSp:setTag(103);
                lbPer:setString(lbPerStr)
            end
            iconSp:setPosition(ccp(60,backSprie:getContentSize().height/2));
            backSprie:addChild(iconSp)
            self.tickSlotBG[idx+1]=iconSp;
            
            
            local function touch2()
                if self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                end
                G_showFleetSlotInfoDialog(self.layerNum+1,self.tanksSlotTab[idx+1])
            end
            
            
            
            local menuItem2 = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch2,11,nil,nil)
            menuItem2:setEnabled(infoBtnEnable)
            menuItem2:setVisible(infoBtnEnable)
            local menu2 = CCMenu:createWithItem(menuItem2);
            menu2:setPosition(ccp(backSprie:getContentSize().width-155,backSprie:getContentSize().height/2));
            menu2:setTouchPriority(-(self.layerNum-1)*20-2);
            backSprie:addChild(menu2,3);



            return cell
   
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end


end

function tankDialogTab2:tick()
    

    local isChange=false;
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    if self.type~=2 then
        if SizeOfTable(self.tanksSlotTab)>0 then
            self.noAtkLb:setVisible(false)
            self.sendMenu:setVisible(false)
        else
            self.noAtkLb:setVisible(true)
            self.sendMenu:setVisible(true)
        end
    end

    if SizeOfTable(self.tanksSlotTab)~=SizeOfTable(self.tickSlotTab) then
        
        for k,v in pairs(self.tickSlotTab) do
            v:removeFromParentAndCleanup(true)
            v=nil
        end

        self.tickSlotTab={}
        self.tv:reloadData()
        do
            return
        end

    end
    
    
    for k,v in pairs(self.tickSlotTab) do
        local cellTankSlot = self.tanksSlotTab[k]
        -- 是否为海域争夺战队列
        local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
        -- 军团集结队列
        local gatherStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
        if gatherStatus and gatherStatus < armyGatherVoApi:getArriveCaptainStatus() then
            if self.tickSlotBG[k]:getTag()~=106 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local str1, str2 = armyGatherVoApi:getSlotStr(cellTankSlot, gatherStatus)
            if v.statusLb then
                v.statusLb:setString(str1)
            end
            lbPer:setString(str2)
        elseif self.tanksSlotTab[k].isGather==2 and self.tanksSlotTab[k].bs==nil then
            
            if self.tickSlotBG[k]:getTag()~=100 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end

            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[k].slotId)
            local per=nowRes/maxRes
            v:setPercentage(per*100);


            local totleRes=maxRes
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            if nowRes>=totleRes then
               nowRes=totleRes
            end

            lbPer:setString(getlocal("stayForResource",{FormatNumber(math.floor(nowRes)),FormatNumber(totleRes)}))
        elseif self.tanksSlotTab[k].isHelp~=nil and self.tanksSlotTab[k].bs==nil and self.tanksSlotTab[k].isGather~=4 and self.tanksSlotTab[k].isGather~=5 then
            if self.tickSlotBG[k]:getTag()~=104 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            
            local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId))
            lbPer:setString(getlocal("attckarrivade",{time}))
        elseif (self.tanksSlotTab[k].isGather==4 or self.tanksSlotTab[k].isGather==5) and self.tanksSlotTab[k].bs==nil then
            if self.tickSlotBG[k]:getTag()~=105 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end

            v:setPercentage(100);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")

        elseif self.tanksSlotTab[k].isGather==3 and self.tanksSlotTab[k].bs==nil then
            if self.tickSlotBG[k]:getTag()~=101 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end

            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[k].slotId)
            --local per=nowRes/maxRes
            v:setPercentage(100);


            local totleRes=maxRes
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")

            --lbPer:setString(getlocal("stayForResource",{FormatNumber(math.floor(totleRes)),FormatNumber(totleRes)}))

        elseif self.tanksSlotTab[k].bs~=nil then
            if self.tickSlotBG[k]:getTag()~=102 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end
            
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            
            local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId))
            lbPer:setString(getlocal("returnarrivade",{time}))
            if lefttime<=0 then
                
                for k,v in pairs(self.tickSlotTab) do
                    v:removeFromParentAndCleanup(true)
                    v=nil
                end

                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end
        
        else
            if self.tickSlotBG[k]:getTag()~=103 and isDomainWarSlot==false then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self.tv:reloadData()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            
            local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId))
            lbPer:setString(getlocal("attckarrivade",{time}))
            if lefttime<=0 then
                if isDomainWarSlot==true and self.tanksSlotTab[k] and self.tanksSlotTab[k].isArrivalFlag==nil then
                    self.tanksSlotTab[k].isArrivalFlag = true
                    self:clearFleetSlotTv()
                else
                    if self.tanksSlotTab[k] and self.tanksSlotTab[k].signState==1 then
                        self:clearFleetSlotTv()
                    end
                end
            end
        end

    end
end

function tankDialogTab2:clearFleetSlotTv()
    for k,v in pairs(self.tickSlotTab) do
        v:removeFromParentAndCleanup(true)
        v=nil
    end
    self.tickSlotBG={}

    self.tickSlotTab={}
    self.tanksSlotTab={}
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    self.tv:reloadData()
end

--用户处理特殊需求,没有可以不写此方法
function tankDialogTab2:doUserHandler()

end

function tankDialogTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil;
    self.tv=nil;
    self.tanksSlotTab={};
    self.tanksSlotTab=nil;
    self.tickSlotTab={}
    self.tickSlotTab=nil;
    self.layerNum=nil;
    self.noAtkLb=nil;
    self.sendBtn=nil;
    self.sendMenu=nil;
    G_rp("public/acNewUI")
end
