warEventDialog=smallDialog:new()

function warEventDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

	self.dialogHeight=400
    self.dialogWidth=550

    -- tabelview对象
    self.refreshData.tableView=nil;
    -- 刷新敌军来袭
    self.refreshData.enemyTab={}
    -- 刷新协防
    self.refreshData.helpTab={}

    --敌军来袭相关tabel
    self.enemyComingTab={}
    -- 出征相关tabel
    self.tanksSlotTab={}
    self.tickSlotTab={}
    self.tickSlotBG={}
    -- 协防相关tabel
    self.helpDefendTab={}
    self.helpDefendFlag=false

    self.enemyTabIndex = 1
    self.helpTabIndex = 1
    self.enemyLineCount = 1
    self.travelLineCount = 1
    self.helpLineCount = 1

    return nc
end

function warEventDialog:create(layerNum)
    local sd=warEventDialog:new()
    sd:init(layerNum)
    return sd
end

--bgSrc:9宫格背景图片 size:对话框大小 isuseami:是否有动画效果 layerNum:层次 title:标题 
function warEventDialog:init(bgSrc,size,fullRect,inRect,layerNum,title)

    self.isTouch=false
    self.isUseAmi=false

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)

    -- 关闭按钮触发事件
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(self.bgSize.width-30,self.bgSize.height-23)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,1)

    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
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
        titleLb:setColor(G_ColorWhite)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
        dialogBg:addChild(titleLb)
    end

    base:addNeedRefresh(self)
    --self.refreshData.countdownTab={}

    local cellWidth=self.bgLayer:getContentSize().width-10
    local cellHeight=135

    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local num=SizeOfTable(enemyVoApi:getEnemyAll()) + SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots()) + helpDefendVoApi:getHelpDefendNum()
            return num
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            -- 获取敌军来袭table 判断是否还有数据没显示
            self.enemyComingTab=enemyVoApi:getEnemyAll()
            local enemyVo=self.enemyComingTab[self.enemyLineCount]
            -- 获取出征table 判断是否还有数据没显示
            self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
            -- 获取协防table 判断是否还有数据没显示
            self.helpDefendTab=helpDefendVoApi:getHelpDefendAll()
            local helpDefendVo=self.helpDefendTab[self.helpLineCount]
            -- 开始添加cell
            if enemyVo~=nil then -- 敌军来袭
                local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(5,5,2,2),function()end)
                bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(bgSprie,1)

                local borderSp=LuaCCScale9Sprite:createWithSpriteFrameName("ui22_slot_border1.png",CCRect(24,24,2,2),function()end)
                borderSp:setContentSize(bgSprie:getContentSize())
                borderSp:setPosition(getCenterPoint(bgSprie))
                bgSprie:addChild(borderSp)
            
                local icon=CCSprite:createWithSpriteFrameName("ui22_slot_icon4.png")
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(50,cellHeight/2))
                bgSprie:addChild(icon,2)
            
                local height=bgSprie:getContentSize().height
                local width=icon:getContentSize().width

                local nameStr=enemyVo.attackerName
                local nameLabel
                if enemyVo.islandType==6 then
                    local titleStr = getlocal("enemyComingPlayer",{nameStr})
                    if enemyVo.isdeadfight and enemyVo.isdeadfight == 1 then
                        titleStr = getlocal("plane_skill_invadeTitle", {nameStr})
                    end
                    nameLabel=GetTTFLabel(titleStr,20)
                else
                    nameLabel=GetTTFLabel(getlocal("enemyComingIslands",{nameStr}),20)
                end
                nameLabel:setAnchorPoint(ccp(0,0.5))
                nameLabel:setPosition(ccp(120,height-35))
                bgSprie:addChild(nameLabel,2)
            
                local locationLabel=GetTTFLabel(getlocal("city_info_coordinate")..":"..getlocal("city_info_coordinate_style",{enemyVo.place[1],enemyVo.place[2]}),20)
                locationLabel:setAnchorPoint(ccp(0,0.5))
                locationLabel:setPosition(ccp(nameLabel:getPositionX(),height/2))
                bgSprie:addChild(locationLabel,2)
            
                local time=enemyVo.time-base.serverTime
                if time<0 then
                    time=0
                end
                local timeStr=GetTimeStr(time)
                local countdownLabel=GetTTFLabel(getlocal("attackedTime",{timeStr}),20)
                countdownLabel:setAnchorPoint(ccp(0,0.5))
                countdownLabel:setPosition(ccp(nameLabel:getPositionX(),35))
                bgSprie:addChild(countdownLabel,2)
                --self.refreshData.countdownTab[idx+1]={time=time,label=countdownLabel}
                self.refreshData.enemyTab[self.enemyTabIndex]={time=time,label=countdownLabel}
                self.enemyLineCount=self.enemyLineCount+1
                self.enemyTabIndex=self.enemyTabIndex+1

                -- 设置死斗阵容的按钮
                if enemyVo.islandType==6 and enemyVo.isdeadfight and enemyVo.isdeadfight == 1 and planeZjgxVoApi:checkSwitchOpen() == true then
                    local function showFormationSet()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        planeZjgxVoApi:showSetFormationDialog(layerNum+1)
                    end
                    G_addBtn(bgSprie, layerNum, ccp(G_getW(bgSprie)-10, 10), getlocal("plane_skill_btnSetFormation"), "newUI_btn1.png", "newUI_btn1.png", showFormationSet,{anchorCcp=ccp(1, 0), touchNum=2, childNum=1})
                end

            elseif self.tanksSlotTab[self.travelLineCount]~=nil then  -- 出征
                local travelIdx = self.travelLineCount-1
                local cellTankSlot = self.tanksSlotTab[travelIdx+1]
                -- 是否为海域争夺战队列
                local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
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
                local tType=self.tanksSlotTab[travelIdx+1].type
                if self.tanksSlotTab[travelIdx+1].type==9 then
                    nameStr = attackTankSoltVoApi:getAttackLandName(self.tanksSlotTab[travelIdx+1])
                    nameStr=nameStr.." Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"..nameStr
                    end
                elseif self.tanksSlotTab[travelIdx+1].type==8 then
                    nameStr=heroTrialVoApi:getAttackSoltName(self.tanksSlotTab[travelIdx+1].level).." Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"..heroTrialVoApi:getAttackSoltName(self.tanksSlotTab[travelIdx+1].level)
                    end
                elseif (self.tanksSlotTab[travelIdx+1].type>0 and self.tanksSlotTab[travelIdx+1].type<6) or self.tanksSlotTab[travelIdx+1].type==7 then
                    if self.tanksSlotTab[travelIdx+1].type==7 then
                        nameStr=rebelVoApi:getRebelName(self.tanksSlotTab[travelIdx+1].level,self.tanksSlotTab[travelIdx+1].rebelIndex).." Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                        if G_getCurChoseLanguage()=="ar" then
                            nameStr=" Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"..rebelVoApi:getRebelName(self.tanksSlotTab[travelIdx+1].level,self.tanksSlotTab[travelIdx+1].rebelIndex)
                        end
                    else
                        nameStr=getlocal("world_island_"..self.tanksSlotTab[travelIdx+1].type).." Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                        if G_getCurChoseLanguage()=="ar" then
                            nameStr=" Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"..getlocal("world_island_"..self.tanksSlotTab[travelIdx+1].type)
                        end
                    end
                elseif self.tanksSlotTab[travelIdx+1].type==100 then
                    nameStr=getlocal("invader_difficult2",{self.tanksSlotTab[travelIdx+1].grade}).." "..invaderVoApi:getRobotNameStr(self.tanksSlotTab[travelIdx+1].tName)
                elseif self.tanksSlotTab[travelIdx+1].type==G_landType_alienMoster then
                    nameStr = alienMonsterVoApi:getMonsterNameStr(self.tanksSlotTab[travelIdx+1].level,self.tanksSlotTab[travelIdx+1].msid)
                elseif self.tanksSlotTab[travelIdx+1].type==G_landType_omegaTeam then
                    nameStr = omegaTeamVoApi:getOmegaTeamName()
                elseif tType==G_landType_infoStation_t1 or tType==G_landType_infoStation_t2 or tType==G_landType_infoStation_t4 then
                    nameStr = infoStationVoApi:getMapNpcName(tType, self.tanksSlotTab[travelIdx+1])
                else
                    if self.tanksSlotTab[travelIdx+1].targetid and self.tanksSlotTab[travelIdx+1].targetid[1] and self.tanksSlotTab[travelIdx+1].targetid[2] then
                        nameStr = "("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                    end
                    if self.tanksSlotTab[travelIdx+1].tName and self.tanksSlotTab[travelIdx+1].level then
                        nameStr=self.tanksSlotTab[travelIdx+1].tName.." Lv."..self.tanksSlotTab[travelIdx+1].level
                    elseif self.tanksSlotTab[travelIdx+1].bs then
                        nameStr = getlocal("fleet_slot_state_back")
                    end
                end
                
                local labName=GetTTFLabelWrap(nameStr,20,CCSizeMake(24*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                labName:setAnchorPoint(ccp(0,0.5));
                labName:setPosition(ccp(120,backSprie:getContentSize().height-35))
                backSprie:addChild(labName)
                            
                AddProgramTimer(backSprie,ccp(250,backSprie:getContentSize().height/2-20),9,12,getlocal("attckarrivade"),"newUI_proBkg2.png","newUI_pro2.png",11,nil,nil,nil,20)
                local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
                moneyTimerSprite.statusLb = labName
                self.tickSlotTab[travelIdx+1]=moneyTimerSprite;
                
                local armyStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
                --判断如果不为采集满 并且不为协防已经到达那种 就显示正确的进度条
                if cellTankSlot.isGather~=3 and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 or armyStatus == armyGatherVoApi:getArriveCaptainStatus() then
                    local lefttime,totaletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                    local per=(totaletime-lefttime)/totaletime*100
                    moneyTimerSprite:setPercentage(per);
                end
                
                local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
                local iconSp;
                local opNum=0 --不知道把图标给隐藏了，有显示需求，增加独立判断
                if armyStatus and armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
                    -- 集结图标
                    iconSp = armyGatherVoApi:getSlotIconSp(cellTankSlot)
                    iconSp:setScale(2)
                    opNum=255

                    local statusStr, timeStr = armyGatherVoApi:getSlotStr(cellTankSlot, armyStatus)

                    labName:setString(statusStr)
                    lbPer:setString(timeStr)
                    
                    armyGatherVoApi:addSlotOperateBtn(armyStatus, cellTankSlot,backSprie,layerNum)
                --情况1 采集中的时候
                elseif cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
                
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(self.tanksSlotTab[travelIdx+1]))
                    iconOccupySp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconOccupySp,1)
                    iconSp:setTag(100);
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[travelIdx+1].slotId)

                    local per=nowRes/maxRes*100
                    moneyTimerSprite:setPercentage(per)
                    if nowRes>=maxRes then
                       nowRes=maxRes
                    end

                    lbPer:setString(getlocal("stayForResource",{FormatNumber(nowRes),FormatNumber(maxRes)}))
                    
                    local function backTouch()

                        if self.refreshData.tableView:getIsScrolled()==true then
                            do
                                return
                            end
                        end
                        local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                        if nowRes<maxRes then

                            local function backSure()

                                local function serverBack(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        self.tickSlotBG={}
                                        self.tickSlotTab={}
                                        self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        if self and self.refreshData and self.refreshData.tableView then
                                            local recordPoint=self.refreshData.tableView:getRecordPoint()
                                            self:resetTabIndex()
                                            self.refreshData.tableView:reloadData()
                                            self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        end
                                        enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                                    end
                                 end
                                if self.tanksSlotTab and self.tanksSlotTab[travelIdx+1] then
                                    socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)
                                end
                            end
                            
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backSure,getlocal("dialog_title_prompt"),getlocal("fleetStaying"),nil,layerNum+1)
                        else

                                local function serverBack(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        self.tickSlotBG={}
                                        self.tickSlotTab={}
                                        self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        if self and self.refreshData and self.refreshData.tableView then
                                            local recordPoint=self.refreshData.tableView:getRecordPoint()
                                            self:resetTabIndex()
                                            self.refreshData.tableView:reloadData()
                                            self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        end
                                        enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                                    end
                                 end
                                socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)

                        end

                        
                    end
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(backMenu)
                --情况2 采集满的时候
                elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(self.tanksSlotTab[travelIdx+1]))
                    iconOccupySp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconOccupySp,1)
                    iconSp:setTag(101);
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[travelIdx+1].slotId)

                    local per=100
                    moneyTimerSprite:setPercentage(per)

                    lbPer:setString(getlocal("stayForResource",{FormatNumber(maxRes),FormatNumber(maxRes)}))
                    
                    local function backTouch()
                    
                        local function serverBack(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                self.tickSlotBG={}
                                self.tickSlotTab={}
                                self.tanksSlotTab={}
                                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                if self and self.refreshData and self.refreshData.tableView then
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    self.refreshData.tableView:reloadData()
                                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                end
                                enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                            end
                         end
                        socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)
                        
                    end
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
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
                                            end
                                        end
                                        for k,v in pairs(self.tickSlotTab) do
                                            v:removeFromParentAndCleanup(true)
                                            v=nil
                                        end
                                        --self.tickSlotTab={}
                                        --self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        if self and self.refreshData and self.refreshData.tableView then
                                            local recordPoint=self.refreshData.tableView:getRecordPoint()
                                            self:resetTabIndex()
                                            self.refreshData.tableView:reloadData()
                                            self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        end
                                        if base.heroSwitch==1 then
                                            --请求英雄数据
                                            local function heroGetlistHandler(fn,data)
                                                local ret,sData=base:checkServerData(data)
                                                if ret==true then

                                                end
                                            end
                                            socketHelper:heroGetlist(heroGetlistHandler)
                                        end
                                        --更新邮件
                                        --G_updateEmailList(2)
                                  end
                            end
                            local cronidSend=self.tanksSlotTab[travelIdx+1].slotId;
                            local targetSend=self.tanksSlotTab[travelIdx+1].targetid;
                            local attackerSend=playerVoApi:getUid()

                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack);
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                        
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
                    
                    local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1)
                        local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2));
                    menu1:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(menu1,3);

                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId))
                    lbPer:setString(getlocal("attckarrivade",{time}))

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
                    
                    lbPer:setString(strDefend)
                    local function backTouch()
                        local function serverBack(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                self.tickSlotBG={}
                                self.tickSlotTab={}
                                self.tanksSlotTab={}
                                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                if self and self.refreshData and self.refreshData.tableView then
                                    local recordPoint=self.refreshData.tableView:getRecordPoint()
                                    self:resetTabIndex()
                                    self.refreshData.tableView:reloadData()
                                    self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                               end enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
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
                    local backItem=GetButtonItem6("ui2022_btnReturn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(backMenu)
                --情况5 返航的时候
                elseif self.tanksSlotTab[travelIdx+1].bs~=nil then
                    
                    local function touch1()
                        if self.refreshData.tableView:getIsScrolled()==true then
                            do
                                return
                            end
                        end
                    
                        local function speedBack()
                            local function troopBackSpeedupCallBack(fn,data)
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
                                            if v then
                                                v:removeFromParentAndCleanup(true)
                                                v=nil
                                            end
                                        end
                                        self.tickSlotBG={}
                                        self.tickSlotTab={}
                                        self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        if self and self.refreshData and self.refreshData.tableView then
                                            local recordPoint=self.refreshData.tableView:getRecordPoint()
                                            self:resetTabIndex()
                                            -- 返航时加速结束，则刷新列表
                                            self.refreshData.tableView:reloadData()
                                            -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        end
                                  end
                            end
                            if self.tanksSlotTab[travelIdx+1]~=nil then
                                local cidSend=self.tanksSlotTab[travelIdx+1].slotId
                                socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack)
                            end
                        end
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                        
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
                    menu1:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    menu1:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu1,3)

                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconReturnSp = CCSprite:createWithSpriteFrameName("IconReturn-.png")
                    iconReturnSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconReturnSp,1)
                    iconSp:setTag(102)
                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId))
                    lbPer:setString(getlocal("returnarrivade",{time}))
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
                                            end
                                        end
                                        for k,v in pairs(self.tickSlotTab) do
                                            v:removeFromParentAndCleanup(true)
                                            v=nil
                                        end
                                        self.tickSlotTab={}
                                        if(self.tanksSlotTab[travelIdx+1].targetid[1] and self.tanksSlotTab[travelIdx+1].targetid[2])then
                                            eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                                        end
                                        self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        if self and self.refreshData and self.refreshData.tableView then
                                            local recordPoint=self.refreshData.tableView:getRecordPoint()
                                            self:resetTabIndex()
                                            self.refreshData.tableView:reloadData()
                                            self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        end
                                        if base.heroSwitch==1 then
                                            --请求英雄数据
                                            local function heroGetlistHandler(fn,data)
                                                local ret,sData=base:checkServerData(data)
                                                if ret==true then

                                                end
                                            end
                                            socketHelper:heroGetlist(heroGetlistHandler)
                                        end
                                        --更新邮件
                                        --G_updateEmailList(2)
                                  end
                            end
                            local cronidSend=self.tanksSlotTab[travelIdx+1].slotId
                            local targetSend=self.tanksSlotTab[travelIdx+1].targetid
                            local attackerSend=playerVoApi:getUid()

                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack)
                            if invaderVoApi and invaderVoApi:isOpen() > 0 then
                                local events = {invader_1={type=1,value=1}}
                                statisticsHelper:behaviorEvents(events)
                                statisticsHelper:behaviorEvents({},1,1,"invader_1")
                            end
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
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
                                    if self.tanksSlotTab[travelIdx+1].type == 100 and invaderVoApi then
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
                    menu1:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    menu1:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu1,3)

                    local time=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                    local lbPerStr = getlocal("attckarrivade",{GetTimeStr(time)})
                    if time<=0 then
                        lbPerStr = getlocal("allianceDomain_war_fighting")
                    end
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconAttackSp = CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                    iconAttackSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconAttackSp,1)
                    iconSp:setTag(103)
                    lbPer:setString(lbPerStr)
                end
                iconSp:setOpacity(opNum)
                iconSp:setPosition(ccp(50,backSprie:getContentSize().height/2))
                backSprie:addChild(iconSp)
                self.tickSlotBG[travelIdx+1]=iconSp
                if armyStatus ~= 0 then
                    local function touch2()
                        if self.refreshData.tableView:getIsScrolled()==true then
                                do
                                    return
                                end
                        end
                        G_showFleetSlotInfoDialog(layerNum+1,self.tanksSlotTab[travelIdx+1])
                    end
                    local menuItem2 = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch2,11,nil,nil)
                    local menu2 = CCMenu:createWithItem(menuItem2)
                    menu2:setPosition(ccp(backSprie:getContentSize().width-110,backSprie:getContentSize().height/2))
                    menu2:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu2,3)
                end
                self.travelLineCount=self.travelLineCount+1
            elseif helpDefendVo~=nil then  -- 协防

                local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(5,5,2,2),function()end)
                bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(bgSprie,1)

                local borderSp=LuaCCScale9Sprite:createWithSpriteFrameName("ui22_slot_border2.png",CCRect(24,24,2,2),function()end)
                borderSp:setContentSize(bgSprie:getContentSize())
                borderSp:setPosition(getCenterPoint(bgSprie))
                bgSprie:addChild(borderSp)
            
                local icon=CCSprite:createWithSpriteFrameName("ui22_slot_icon5.png")
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(50,cellHeight/2))
                bgSprie:addChild(icon,2)
            
                local height=bgSprie:getContentSize().height
                local width=icon:getContentSize().width

                local nameStr=helpDefendVo.name
                local nameLabel=GetTTFLabel(nameStr,20)
                nameLabel:setAnchorPoint(ccp(0,0.5))
                nameLabel:setPosition(ccp(120,height-35))
                bgSprie:addChild(nameLabel,2)
                nameLabel:setColor(G_ColorWhite)
                if self.refreshData.nameTab==nil then
                    self.refreshData.nameTab={}
                end
                self.refreshData.nameTab[idx+1]={nameLabel=nameLabel}
            
                local time=0
                if helpDefendVo.time then
                    time=helpDefendVo.time-base.serverTime
                end
                if time<0 then
                    time=0
                end
                local countdownLabel
                if helpDefendVo.status==2 then
                    countdownLabel=GetTTFLabel(getlocal("help_defending"),20)
                    nameLabel:setColor(G_ColorGreen2)
                    countdownLabel:setColor(G_ColorGreen2)
                else
                    if helpDefendVo.status==1 or (helpDefendVo.status==0 and time<=0) then
                        countdownLabel=GetTTFLabel(getlocal("coverWaitting"),20)
                    elseif (helpDefendVo.status==0 and time>0) then
                        local timeStr=GetTimeStr(time)
                        countdownLabel=GetTTFLabel(getlocal("coverArriving",{timeStr}),20)
                    end
                    countdownLabel:setColor(G_ColorWhite)
                end
                countdownLabel:setAnchorPoint(ccp(0,0.5))
                countdownLabel:setPosition(ccp(nameLabel:getPositionX(),35))
                bgSprie:addChild(countdownLabel,2)
                --self.refreshData.countdownTab[idx+1]={time=time,label=countdownLabel}
                self.refreshData.helpTab[self.helpTabIndex]={time=time,label=countdownLabel}
                self.helpTabIndex=self.helpTabIndex+1
                local function touchInfo(tag,object)
                    if self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getIsScrolled()==false then
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local hdAll=helpDefendVoApi:getHelpDefendAll()
                        if hdAll and SizeOfTable(hdAll)>0 then
                            local cid="c"..tag
                            local hdVo=helpDefendVoApi:getHelpDefend(cid)
                            local isCallback=false
                            -- local hdVo=hdAll[tag]
                            -- print("SizeOfTable(tankInfoTab)",SizeOfTable(hdVo.tankInfoTab))
                            if hdVo and hdVo.tankInfoTab and SizeOfTable(hdVo.tankInfoTab)>0 then
                                if hdVo.lastTime==0 then
                                    isCallback=true
                                else
                                    helpDefendVoApi:showHelpDefenseDetail(layerNum+1,hdVo) 
                                end                 
                            else
                                isCallback=true
                            end

                            if isCallback==true and hdVo and hdVo.id and hdVo.uid then
                                local function troopGetCallBack(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        if sData.data and sData.data.helpDefenseInfo then
                                            helpDefendVoApi:formatTankInfo(cid,sData.data.helpDefenseInfo)
                                            local hdefendVo=helpDefendVoApi:getHelpDefend(cid)
                                            if hdefendVo and hdefendVo.tankInfoTab and SizeOfTable(hdefendVo.tankInfoTab)>0 then
                                                helpDefendVoApi:showHelpDefenseDetail(layerNum+1,hdefendVo) 
                                            end                
                                        end
                                    end
                                end
                                socketHelper:troopGethelpdefense(hdVo.id,hdVo.uid,troopGetCallBack)
                            end
                        end
                    end
                end
                local menuItemInfo = GetButtonItem6("ui2022_btnHelpSet.png",touchInfo)
                menuItemInfo:setPosition(bgSprie:getContentSize().width-60,cellHeight/2)
                local menuInfo = CCMenu:createWithItem(menuItemInfo)
                -- menuInfo:setPosition(ccp(cellWidth-menuItemInfo:getContentSize().width/2-20,cellHeight/2))
                menuInfo:setPosition(0,0)
                menuInfo:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(menuInfo,3)
                menuItemInfo:setTag(tonumber(RemoveFirstChar(helpDefendVo.id)))
                self.helpLineCount = self.helpLineCount + 1
                self.helpDefendFlag = true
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-60-20),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.refreshData.tableView,1)
    self.refreshData.tableView:setMaxDisToBottomOrTop(50)

    self:show()

    return self.dialogLayer
end

function warEventDialog:tick()
    
    -- local recordPoint=self.refreshData.tableView:getRecordPoint()
    -- self.refreshData.tableView:reloadData()
    -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
    -- print("tank.size="..SizeOfTable(self.tanksSlotTab).." tick.size="..SizeOfTable(self.tickSlotTab))
    
    -- 敌军来袭
    local flag=enemyVoApi:getFlag()
    if flag==0 then
        local hasEnemy=enemyVoApi:hasEnemy()
        if hasEnemy==true then
            if self.refreshData.tableView~=nil then
                if self.refreshData.enemyTab~=nil then
                    for k,v in pairs(self.refreshData.enemyTab) do
                        self.refreshData.enemyTab[k]=nil
                    end
                end
                self.refreshData.enemyTab={}
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
        else
            self:resetTabIndex()
            if self and self.refreshData and self.refreshData.tableView then
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                -- 如果来袭清0，则重新刷新table
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
        end
        enemyVoApi:setFlag(1)
    else
        if self.refreshData.enemyTab~=nil then
            local enemyAll=enemyVoApi:getEnemyAll()
            for k,v in pairs(enemyAll) do
                if v and v.time and self.refreshData.enemyTab[k] then
                    local time=v.time-base.serverTime
                    if time<0 then
                        time=0
                        self:resetTabIndex()
                        -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                        self.refreshData.tableView:reloadData()
                        -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                    end
                    if self.refreshData.enemyTab[k].label then
                        self.refreshData.enemyTab[k].label:setString(getlocal("attackedTime",{GetTimeStr(time)}))
                    end
                end
            end
        end
    end

    -- 出征
    local isChange=false;
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()

    if (SizeOfTable(self.tanksSlotTab)~=SizeOfTable(self.tickSlotTab)) then
        
        --for k,v in pairs(self.tickSlotTab) do
            --v:removeFromParentAndCleanup(true)
            --v=nil
        --end

        self.tickSlotTab={}
        self:resetTabIndex()
        if self and self.refreshData and self.refreshData.tableView then
            -- local recordPoint=self.refreshData.tableView:getRecordPoint()
            self.refreshData.tableView:reloadData()
            -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
        end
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
                self:resetTabIndex()
                if self and self.refreshData and self.refreshData.tableView then
                    -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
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
                self:resetTabIndex()
                if self and self.refreshData and self.refreshData.tableView then
                    -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                end
            end

            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[k].slotId)
            local per=nowRes/maxRes
            v:setPercentage(per*100)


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
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
            v:setPercentage(100);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
        elseif self.tanksSlotTab[k].isGather==3 and self.tanksSlotTab[k].bs==nil then
            if self.tickSlotBG[k]:getTag()~=101 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end

            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.tanksSlotTab[k].slotId)
            --local per=nowRes/maxRes
            v:setPercentage(100)
            local totleRes=maxRes
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            --lbPer:setString(getlocal("stayForResource",{FormatNumber(math.floor(totleRes)),FormatNumber(totleRes)}))
        elseif self.tanksSlotTab[k].bs~=nil then
            if self.tickSlotBG[k]:getTag()~=102 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
            
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId))
            lbPer:setString(getlocal("returnarrivade",{time}))
            if lefttime<=0 then
                --for k,v in pairs(self.tickSlotTab) do
                    --v:removeFromParentAndCleanup(true)
                    --v=nil
                --end

                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
        
        else
            if self.tickSlotBG[k]:getTag()~=103 and isDomainWarSlot==false then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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

    -- 协防
    local helpDefendNum=helpDefendVoApi:getHelpDefendNum()
    if helpDefendNum==0 and self.helpDefendFlag==true then
        self.helpDefendFlag = false 
        self:resetTabIndex()
        -- local recordPoint = self.refreshData.tableView:getRecordPoint()
        -- 如果协防清0，则刷新table一次
        self.refreshData.tableView:reloadData()
        -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
    elseif helpDefendVoApi:getFlag()==0 then
        if self.refreshData.defendCountLabel then
            self.refreshData.defendCountLabel:setString(getlocal("coverCount",{helpDefendNum,helpDefendVoApi:getMaxNum()}))
        end
        if self.refreshData.tableView~=nil then
            if self.refreshData.helpTab~=nil then
                for k,v in pairs(self.refreshData.helpTab) do
                    self.refreshData.helpTab[k]=nil
                end
            end
            self.refreshData.helpTab={}
            self:resetTabIndex()
            -- local recordPoint=self.refreshData.tableView:getRecordPoint()
            self.refreshData.tableView:reloadData()
            -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
        end
        helpDefendVoApi:setFlag(-1)
    else
        if self.refreshData.helpTab~=nil then
            local helpDefendAll=helpDefendVoApi:getHelpDefendAll()
            for k,v in pairs(helpDefendAll) do
                if v and v.time and self.refreshData.helpTab[k] then
                    local time=0
                    if v.status==0 then
                        time=v.time-base.serverTime
                    end
                    if time<0 then
                        time=0
                        self:resetTabIndex()
                        -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                        self.refreshData.tableView:reloadData()
                        -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                    end
                    -- if self.refreshData.nameTab[k].nameLabel then
                    --     self.refreshData.nameTab[k].nameLabel:setColor(G_ColorWhite)
                    --     if time==0 and v.status==2 then
                    --         self.refreshData.nameTab[k].nameLabel:setColor(G_ColorGreen2)
                    --     end
                    -- end
                    if self.refreshData.helpTab[k].label then
                        self.refreshData.helpTab[k].label:setColor(G_ColorWhite)
                        if time==0 then
                            if v.status==2 then
                                self.refreshData.helpTab[k].label:setString(getlocal("help_defending"))
                                self.refreshData.helpTab[k].label:setColor(G_ColorGreen2)
                            else
                                self.refreshData.helpTab[k].label:setString(getlocal("coverWaitting"))
                            end
                        else
                            self.refreshData.helpTab[k].label:setString(getlocal("coverArriving",{GetTimeStr(time)}))
                        end
                    end
                end
            end
        end
    end

    -- 判断是否还有事件
    local num=SizeOfTable(enemyVoApi:getEnemyAll()) + SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots()) + helpDefendVoApi:getHelpDefendNum()
    if num<=0 then
        self:close()
    end
end

function warEventDialog:clearFleetSlotTv()
    self.tickSlotBG={}
    self.tickSlotTab={}
    self.tanksSlotTab={}
    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    self:resetTabIndex()
    self.refreshData.tableView:reloadData()
end

function warEventDialog:resetTabIndex()
    self.enemyTabIndex = 1
    self.helpTabIndex = 1
    self.enemyLineCount = 1
    self.travelLineCount = 1
    self.helpLineCount = 1
end
