oneWarEventDialog=smallDialog:new()

function oneWarEventDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

	self.dialogHeight=215
    self.dialogWidth=530

    -- tabelview对象
    self.refreshData.tableView=nil;
    -- -- 刷新敌军来袭
    -- self.refreshData.enemyTab={}
    -- -- 刷新协防
    -- self.refreshData.helpTab={}

    --敌军来袭相关tabel
    -- self.enemyComingTab={}
    -- 出征相关tabel
    self.tanksSlotTab={}
    self.tickSlotTab=nil
    self.tickSlotBG=nil
    -- 协防相关tabel
    -- self.helpDefendTab={}
    -- self.helpDefendFlag=false

    -- self.enemyTabIndex = 1
    -- self.helpTabIndex = 1
    -- self.enemyLineCount = 1
    self.travelLineCount = 1
    -- self.helpLineCount = 1
    self.tankSlotIndex = nil
    self.singleEventFlag = false
    self.closeCallBack = nil -- 存储回调方法，关闭方法触摸前调用

    self.myEventDialog = nil -- 此类唯一实例，只许存在一个单一行军窗口

    return nc
end

function oneWarEventDialog:create(layerNum)
    local sd=oneWarEventDialog:new()
    sd:init(layerNum)
    return sd
end

--bgSrc:9宫格背景图片 size:对话框大小 isuseami:是否有动画效果 layerNum:层次 title:标题  slotVo:行军队列的数据vo(行军图标触摸) closeCallBack:触发关闭事件的回调
function oneWarEventDialog:init(bgSrc,size,fullRect,inRect,layerNum,title,slotVo,closeCallBack)

    self.isTouch=false
    self.isUseAmi=false

    local function touchHandler() 
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(530,215)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    if slotVo~=nil then
        self.tankSlotIndex = slotVo.slotId
        self.singleEventFlag = true
    end
    if closeCallBack then
        self.closeCallBack = closeCallBack
    end

    -- 关闭按钮触发事件
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:newClose()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,1)

    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(150)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    self.dialogLayer:addChild(self.bgLayer,2)

    local upForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    upForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+100))
    upForbidBg:ignoreAnchorPointForPosition(false)
    upForbidBg:setAnchorPoint(CCPointMake(0.5,0))
    upForbidBg:setOpacity(0)
    upForbidBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-100))
    upForbidBg:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(upForbidBg,1)

    local bottomForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    bottomForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+30))
    bottomForbidBg:ignoreAnchorPointForPosition(false)
    bottomForbidBg:setAnchorPoint(CCPointMake(0.5,1))
    bottomForbidBg:setOpacity(0)
    bottomForbidBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,30))
    bottomForbidBg:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(bottomForbidBg,1)

    if title then
        local titleLb=GetTTFLabel(title,G_t4)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
        titleLb:setColor(G_ColorWhite)
        dialogBg:addChild(titleLb)
    end

    base:addNeedRefresh(self)
    --self.refreshData.countdownTab={}

    local cellWidth=self.bgLayer:getContentSize().width-10
    local cellHeight=135
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local num = 1
            return num
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if self.tankSlotIndex==nil then
                return cell
            end
            -- 获取出征table 判断是否还有数据没显示
            local slotIndex,slotVo=attackTankSoltVoApi:getSlotIndexById(self.tankSlotIndex)
            if slotVo~=nil then  -- 出征
                travelIdx = attackTankSoltVoApi:getSlotIndexById(self.tankSlotIndex)
                travelIdx = travelIdx - 1
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(5,5,2,2),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight-5))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                backSprie:setTag(1000+travelIdx)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority((-(layerNum-1)*20-2))
                cell:addChild(backSprie,1)
                local nameStr;
                -- for k,v in pairs(slotVo) do
                --     print(k,v)
                -- end
                if slotVo.type==9 then
                    local islandName=attackTankSoltVoApi:getAttackLandName(slotVo)
                    nameStr=islandName.." Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"..islandName
                    end
                elseif slotVo.type==8 then
                    local islandName=G_getIslandName(slotVo.type,nil,slotVo.level or 1)
                    nameStr=islandName.." Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"..islandName
                    end
                elseif (slotVo.type>0 and slotVo.type<6) or slotVo.type==7 then
                    local islandName=G_getIslandName(slotVo.type,nil,slotVo.level or 1,slotVo.rebelIndex or 1,false)
                    nameStr=islandName.." Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..slotVo.level.."("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"..islandName
                    end
                elseif slotVo.type==100 then
                    nameStr=getlocal("invader_difficult2",{slotVo.grade}).." "..invaderVoApi:getRobotNameStr(slotVo.tName)
                elseif slotVo.type==G_landType_alienMoster then
                    nameStr = alienMonsterVoApi:getMonsterNameStr(slotVo.level,slotVo.msid)
                elseif slotVo.type == G_landType_omegaTeam then
                    nameStr = omegaTeamVoApi:getOmegaTeamName()
                elseif slotVo.type==G_landType_infoStation_t1 or slotVo.type==G_landType_infoStation_t2 or slotVo.type==G_landType_infoStation_t4 then
                    nameStr = infoStationVoApi:getMapNpcName(slotVo.type)
                else
                    if slotVo.targetid and slotVo.targetid[1] and slotVo.targetid[2] then
                        nameStr = "("..slotVo.targetid[1]..","..slotVo.targetid[2]..")"
                    end
                    if slotVo.tName and slotVo.level then
                        nameStr=slotVo.tName.." Lv."..slotVo.level
                    elseif slotVo.bs then
                        nameStr = getlocal("fleet_slot_state_back")
                    end
                end
                
                local labName=GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(24*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                labName:setAnchorPoint(ccp(0,0.5));
                labName:setPosition(ccp(105,backSprie:getContentSize().height-35))
                backSprie:addChild(labName)
                            
                AddProgramTimer(backSprie,ccp(233,35),9,12,getlocal("attckarrivade"),"newUI_proBkg2.png","newUI_pro2.png",11,nil,nil,nil,G_getLS(20,16))
                local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
                moneyTimerSprite.statusLb = labName
                self.tickSlotTab = moneyTimerSprite
                
                local cellTankSlot = slotVo
                -- 是否为海域争夺战队列
                local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
                local armyStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
                --判断如果不为采集满 并且不为协防已经到达那种 就显示正确的进度条
                if cellTankSlot.isGather~=3 and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 or armyStatus == armyGatherVoApi:getArriveCaptainStatus() then
                    local lefttime,totaletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                    local per=(totaletime-lefttime)/totaletime*100
                    moneyTimerSprite:setPercentage(per)
                end
                
                local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
                local iconSp;
                local infoBtnEnable = true
                local isShowSp=0
                if armyStatus and armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
                    -- 集结图标
                    iconSp = armyGatherVoApi:getSlotIconSp(cellTankSlot)
                    iconSp:setScale(2)
                    isShowSp=255

                    local statusStr, timeStr = armyGatherVoApi:getSlotStr(cellTankSlot, armyStatus)

                    labName:setString(statusStr)
                    lbPer:setString(timeStr)
                    
                    armyGatherVoApi:addSlotOperateBtn(armyStatus, cellTankSlot,backSprie,layerNum)

                    if armyGatherVoApi:getPartnerWaitStatus() then
                        infoBtnEnable = false
                    end
                --情况1 采集中的时候
                elseif cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(cellTankSlot))
                    iconOccupySp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconOccupySp,1)
                    iconSp:setTag(100)
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                    local per=nowRes/maxRes*100
                    moneyTimerSprite:setPercentage(per)
                    if nowRes>=maxRes then
                       nowRes=maxRes
                    end
                    if lbPer~=nil then
                        lbPer:setString(getlocal("stayForResource",{FormatNumber(nowRes),FormatNumber(maxRes)}))
                    end
                    local function backTouch()
                        if self.refreshData.tableView:getIsScrolled()==true then
                            do return end
                        end
                        local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                        if nowRes<maxRes then

                            local function backSure()

                                local function serverBack(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        self.tickSlotBG=nil
                                        self.tickSlotTab=nil
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self:resetTabIndex()
                                        self.refreshData.tableView:reloadData() 
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)       
                                        enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                    end
                                 end
                                socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                            end
                            
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backSure,getlocal("dialog_title_prompt"),getlocal("fleetStaying"),nil,layerNum+1)
                        else

                                local function serverBack(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        self.tickSlotBG=nil
                                        self.tickSlotTab=nil
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self:resetTabIndex()
                                        self.refreshData.tableView:reloadData()      
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                    end
                                 end
                                socketHelper:troopBack(cellTankSlot.slotId,serverBack)

                        end

                        
                    end
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(backMenu)
                --情况2 采集满的时候
                elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(cellTankSlot))
                    iconOccupySp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconOccupySp,1)
                    iconSp:setTag(101);
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)

                    local per=100
                    moneyTimerSprite:setPercentage(per)
                    if lbPer~=nil then
                        lbPer:setString(getlocal("stayForResource",{FormatNumber(maxRes),FormatNumber(maxRes)}))
                    end
                    local function backTouch()
                    
                        local function serverBack(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                self.tickSlotBG=nil
                                self.tickSlotTab=nil
                                if self and self.refreshData and self.refreshData.tableView then
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    self.refreshData.tableView:reloadData()
                                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                end
                                enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                            end
                         end
                        socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                        
                    end
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(backMenu)
                --情况3 协防正在进行时
                elseif cellTankSlot.isHelp~=nil and cellTankSlot.bs==nil and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconAttackSp = CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                    iconAttackSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconAttackSp,1)
                    iconSp:setTag(104)

                    local function touch1()
                        if self.refreshData.tableView:getIsScrolled()==true then
                            do return end
                        end
                        local function cronBack()
                            local function cronAttackCallBack(fn,data)
                                local retTb=G_Json.decode(tostring(data))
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
                                    if self.tickSlotTab then
                                        self.tickSlotTab:removeFromParentAndCleanup(true)
                                        self.tickSlotTab=nil
                                    end
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    self.refreshData.tableView:reloadData()
                                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    if base.heroSwitch==1 then
                                        --请求英雄数据
                                        local function heroGetlistHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then

                                            end
                                        end
                                        socketHelper:heroGetlist(heroGetlistHandler)
                                    end
                                end
                            end
                            local cronidSend=cellTankSlot.slotId;
                            local targetSend=cellTankSlot.targetid;
                            local attackerSend=playerVoApi:getUid()
                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack);
                        end
    
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)                    
                        if leftTime>=0 then
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                             if needGemsNum>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                do return end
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
                                    smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                else
                                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                end
                             end
                         end
                    end
                    
                    local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                        local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2));
                    menu1:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(menu1,3);

                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId))
                    if lbPer~=nil then
                        lbPer:setString(getlocal("attckarrivade",{time}))
                    end
                --情况4 协防已经达到的时候
                elseif (cellTankSlot.isGather==4 or cellTankSlot.isGather==5) and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    iconSp:setTag(105)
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
                    local iconDefenseSp = CCSprite:createWithSpriteFrameName(iconPic)
                    iconDefenseSp:setPosition(getCenterPoint(iconSp))
                    iconDefenseSp:setScale(iconScale)
                    iconSp:addChild(iconDefenseSp,1)
                    local per=100
                    moneyTimerSprite:setPercentage(per)
                    if lbPer~=nil then
                        lbPer:setString(strDefend)
                    end
                    local function backTouch()
                        local function serverBack(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                self.tickSlotBG=nil
                                self.tickSlotTab=nil
                                -- self.tanksSlotTab={}
                                -- self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                local recordPoint=self.refreshData.tableView:getRecordPoint()
                                self:resetTabIndex()
                                self.refreshData.tableView:reloadData()
                                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                            end
                         end
                        if isDomainWarSlot==true then
                            local function sureToBackHandler()
                                socketHelper:cronAttackBackForDomain(serverBack,cellTankSlot.slotId,cellTankSlot.targetid)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToBackHandler,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_slot_back_prompt"),nil,layerNum+1)
                        else
                            socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                        end
                    end
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(backMenu)
                --情况5 返航的时候
                  elseif cellTankSlot.bs~=nil then
            
                    local function touch1()
                        if self.refreshData.tableView:getIsScrolled()==true then
                            do return end
                        end
                        local function speedBack()
                            local function troopBackSpeedupCallBack(fn,data)
                                local retTb=G_Json.decode(tostring(data))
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
                                    if self.tickSlotTab then
                                        self.tickSlotTab:removeFromParentAndCleanup(true)
                                        self.tickSlotTab=nil
                                    end
                                    self.tickSlotBG=nil
                                    self.tickSlotTab=nil
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    -- 返航时加速结束，则刷新列表
                                    self.refreshData.tableView:reloadData()
                                end
                            end
                         if cellTankSlot~=nil then
                                local cidSend=cellTankSlot.slotId
                                socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack)
                         end
                        end
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                        
                        if leftTime>=0 then
                            if isDomainWarSlot==true then
                                allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,cellTankSlot.slotId,function()end)
                            else
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                                if needGemsNum>playerVoApi:getGems() then --金币不足
                                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                    do return end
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
                                        smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                    else
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                    end
                                end
                            end    
                        end
                    end
                    
                    local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                    local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2))
                    menu1:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu1,3)

                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconReturnSp = CCSprite:createWithSpriteFrameName("IconReturn-.png")
                    iconReturnSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconReturnSp,1)
                    iconSp:setTag(102)
                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId))
                    if lbPer~=nil then
                        lbPer:setString(getlocal("returnarrivade",{time}))
                    end
                --情况6 部队前行中
                else
                    local function touch1()
                        if self.refreshData.tableView:getIsScrolled()==true then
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
                                    if self.tickSlotTab then
                                        self.tickSlotTab:removeFromParentAndCleanup(true)
                                        self.tickSlotTab=nil
                                    end
                                    self.tickSlotTab=nil
                                    if(cellTankSlot.targetid[1] and cellTankSlot.targetid[2])then
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                    end
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    self.refreshData.tableView:reloadData()
                                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    if base.heroSwitch==1 then
                                        --请求英雄数据
                                        local function heroGetlistHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then

                                            end
                                        end
                                        socketHelper:heroGetlist(heroGetlistHandler)
                                    end
                                end
                            end
                            local cronidSend=cellTankSlot.slotId
                            local targetSend=cellTankSlot.targetid
                            local attackerSend=playerVoApi:getUid()
                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack)
                            if invaderVoApi and invaderVoApi:isOpen() > 0 then
                                local events = {invader_1={type=1,value=1}}
                                statisticsHelper:behaviorEvents(events)
                                statisticsHelper:behaviorEvents({},1,1,"invader_1")
                            end
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                        
                        if leftTime>=0 then
                            if isDomainWarSlot==true then
                                allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,cellTankSlot.slotId,function()end)
                            else
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                                if needGemsNum>playerVoApi:getGems() then --金币不足
                                    print("金币不足，请充值面板")
                                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                    do return end
                                else
                                    print("确定是否加速面板")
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
                                    if cellTankSlot.type == 100 and invaderVoApi then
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
                                        smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                    else
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                    end
                                end
                            end
                        end
                    end
                    
                    local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1,nil,nil,10)
                        local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-45,backSprie:getContentSize().height/2))
                    menu1:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu1,3)

                    local time=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                    local lbPerStr = getlocal("attckarrivade",{GetTimeStr(time)})
                    if time<=0 then
                        lbPerStr = getlocal("allianceDomain_war_fighting")
                    end
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconAttackSp = CCSprite:createWithSpriteFrameName("armyGather_power.png")
                    iconAttackSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconAttackSp,1)
                    iconSp:setTag(103)
                    iconSp:setScale(2)
                    if lbPer~=nil then
                        lbPer:setString(lbPerStr)
                    end
                end
                iconSp:setOpacity(isShowSp)
                iconSp:setPosition(ccp(50,backSprie:getContentSize().height/2))
                backSprie:addChild(iconSp)
                self.tickSlotBG = iconSp
                local function touch2()
                    if self.refreshData.tableView:getIsScrolled()==true then
                            do
                                return
                            end
                    end
                    G_showFleetSlotInfoDialog(layerNum+1,cellTankSlot,self)               
                end
                local menuItem2 = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch2,11,nil,nil)
                menuItem2:setEnabled(infoBtnEnable)
                menuItem2:setVisible(infoBtnEnable)
                local menu2 = CCMenu:createWithItem(menuItem2)
                menu2:setPosition(ccp(cellWidth-110,backSprie:getContentSize().height/2))
                menu2:setTouchPriority(-(layerNum-1)*20-2)
                backSprie:addChild(menu2,3)
                self.travelLineCount=self.travelLineCount+1
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,cellHeight),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(5,25))
    self.bgLayer:addChild(self.refreshData.tableView,1)
    self.refreshData.tableView:setMaxDisToBottomOrTop(0)

    return self.dialogLayer
end

function oneWarEventDialog:tick()
    if self.refreshData.tableView==nil then
        do return end
    end
    if self.tankSlotIndex~=nil then
        local slotIndex,slotVo = attackTankSoltVoApi:getSlotIndexById(self.tankSlotIndex)
        if slotIndex==nil then
            self:newClose()
            do return end
        end
        local cellTankSlot = slotVo
        -- 是否为海域争夺战队列
        local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
        if self.tickSlotTab~=nil then  
            -- 军团集结队列
            local gatherStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
            if gatherStatus and gatherStatus < armyGatherVoApi:getArriveCaptainStatus() then
                if self.tickSlotBG:getTag()~=106 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    if self and self.refreshData and self.refreshData.tableView then
                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                        self.refreshData.tableView:reloadData()
                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                    end
                end
                local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                local per=(totletime-lefttime)/totletime*100
                self.tickSlotTab:setPercentage(per)
                local lbPer = tolua.cast(self.tickSlotTab:getChildByTag(12),"CCLabelTTF")
                local str1, str2 = armyGatherVoApi:getSlotStr(cellTankSlot, gatherStatus)
                if self.tickSlotTab.statusLb then
                    self.tickSlotTab.statusLb:setString(str1)
                end
                lbPer:setString(str2)
            elseif slotVo.isGather==2 and slotVo.bs==nil then
                if self.tickSlotBG and self.tickSlotBG:getTag()~=100 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end

                local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(slotVo.slotId)
                local per=nowRes/maxRes
                self.tickSlotTab:setPercentage(per*100)
                local totleRes=maxRes
                local lbPer = tolua.cast(self.tickSlotTab:getChildByTag(12),"CCLabelTTF")
                if nowRes>=totleRes then
                   nowRes=totleRes
                end
                if lbPer then
                    lbPer:setString(getlocal("stayForResource",{FormatNumber(math.floor(nowRes)),FormatNumber(totleRes)}))
                end
            elseif slotVo.isHelp~=nil and slotVo.bs==nil and slotVo.isGather~=4 and slotVo.isGather~=5 then
                if self.tickSlotBG and self.tickSlotBG:getTag()~=104 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
                local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId)
                local per=(totletime-lefttime)/totletime*100
                self.tickSlotTab:setPercentage(per);
                local lbPer = tolua.cast(self.tickSlotTab:getChildByTag(12),"CCLabelTTF")
                if lbPer~=nil then
                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId))
                    lbPer:setString(getlocal("attckarrivade",{time}))
                end
            elseif (slotVo.isGather==4 or slotVo.isGather==5) and slotVo.bs==nil then
                if self.tickSlotBG and self.tickSlotBG:getTag()~=105 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
                self.tickSlotTab:setPercentage(100);
            elseif slotVo.isGather==3 and slotVo.bs==nil then
                if self.tickSlotBG and self.tickSlotBG:getTag()~=101 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
                self.tickSlotTab:setPercentage(100)
            elseif slotVo.bs~=nil then
                if self.tickSlotBG and self.tickSlotBG:getTag()~=102 then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
                local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId)
                local per=(totletime-lefttime)/totletime*100
                self.tickSlotTab:setPercentage(per)
                local lbPer = tolua.cast(self.tickSlotTab:getChildByTag(12),"CCLabelTTF")
                if lbPer~=nil then
                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId))
                    lbPer:setString(getlocal("returnarrivade",{time}))
                end
                if lefttime<=0 then
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    self.refreshData.tableView:reloadData()
                end
            else
                if self.tickSlotBG and self.tickSlotBG:getTag()~=103 and isDomainWarSlot==false then
                    self.tickSlotBG=nil
                    self.tickSlotTab=nil
                    self:resetTabIndex()
                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
                local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId)
                local per=(totletime-lefttime)/totletime*100
                self.tickSlotTab:setPercentage(per);
                local lbPer = tolua.cast(self.tickSlotTab:getChildByTag(12),"CCLabelTTF")
                if lbPer~=nil then
                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(slotVo.slotId))
                    lbPer:setString(getlocal("attckarrivade",{time}))
                end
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
end

function oneWarEventDialog:clearFleetSlotTv()
    self.tickSlotBG=nil
    self.tickSlotTab=nil
    self:resetTabIndex()
    self.refreshData.tableView:reloadData()
end

function oneWarEventDialog:resetTabIndex()
    self.enemyTabIndex = 1
    self.helpTabIndex = 1
    self.enemyLineCount = 1
    self.travelLineCount = 1
    self.helpLineCount = 1
end

-- 新的关闭方法
function oneWarEventDialog:newClose() 
    if self.closeCallBack then
        local newCloseFunc = self.closeCallBack
        newCloseFunc()
    end
    self:close()
    self.myEventDialog = nil
end

-- --bgSrc:9宫格背景图片 size:对话框大小 isuseami:是否有动画效果 layerNum:层次 title:标题  slotVo:行军队列的数据vo(行军图标触摸) closeCallBack:触发关闭事件的回调
function oneWarEventDialog:initDialog(bgSrc,size,fullRect,inRect,layerNum,title,slotVo,closeCallBack)
    if self.myEventDialog==nil then
        self.myEventDialog = self:init(bgSrc,size,fullRect,inRect,layerNum,title,slotVo,closeCallBack)
        return self.myEventDialog
    else
        return nil
    end
end

function oneWarEventDialog:dispose()
    self.dialogHeight=400
    self.dialogWidth=550

    -- tabelview对象
    self.refreshData.tableView=nil
    -- 刷新敌军来袭
    -- self.refreshData.enemyTab=nil
    -- -- 刷新协防
    -- self.refreshData.helpTab=nil

    --敌军来袭相关tabel
    -- self.enemyComingTab=nil
    -- 出征相关tabel
    self.tanksSlotTab=nil
    self.tickSlotTab=nil
    self.tickSlotBG=nil
    -- 协防相关tabel
    -- self.helpDefendTab=nil
    -- self.helpDefendFlag=false

    -- self.enemyTabIndex = 1
    -- self.helpTabIndex = 1
    -- self.enemyLineCount = 1
    self.travelLineCount = 1
    -- self.helpLineCount = 1

    self.singleEventFlag = false
    self.closeCallBack = nil
    self.myEventDialog = nil -- 此类唯一实例，只许存在一个单一行军窗口
    self = nil
end



