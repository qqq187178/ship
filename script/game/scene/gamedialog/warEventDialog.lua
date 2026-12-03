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

    --self.parent=parent
    --self.cityID=cityID
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackInfoDialog"
    require "luascript/script/game/scene/gamedialog/allianceDialog/helpDefenseInfoDialog"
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

    local function touchHandler() 
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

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
        local titleLb=GetTTFLabel(title,40)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    base:addNeedRefresh(self)
    --self.refreshData.countdownTab={}

    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local num=SizeOfTable(enemyVoApi:getEnemyAll()) + SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots()) + helpDefendVoApi:getHelpDefendNum()
            return num
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth=self.bgLayer:getContentSize().width-40
            local cellHeight=140
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local cellWidth=self.bgLayer:getContentSize().width-40
            local cellHeight=140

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
                local function touch()
                end
                local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemRedBg.png",CCRect(20, 20, 10, 10),touch)
                bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(bgSprie,1)
            
                local icon=CCSprite:createWithSpriteFrameName("Icon_warn.png")
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(10,cellHeight/2-5))
                icon:setScaleX(0.75)
                icon:setScaleY(0.75)
                bgSprie:addChild(icon,2)
            
                local height=bgSprie:getContentSize().height-10
                local width=icon:getContentSize().width-10

                local nameStr=enemyVo.attackerName
                local nameLabel
                if enemyVo.islandType==6 then
                    nameLabel=GetTTFLabel(getlocal("enemyComingPlayer",{nameStr}),28)
                else
                    nameLabel=GetTTFLabel(getlocal("enemyComingIslands",{nameStr}),28)
                end
                nameLabel:setAnchorPoint(ccp(0,1))
                nameLabel:setPosition(ccp(width,height))
                bgSprie:addChild(nameLabel,2)
            
                local locationLabel=GetTTFLabel(getlocal("city_info_coordinate")..":"..getlocal("city_info_coordinate_style",{enemyVo.place[1],enemyVo.place[2]}),25)
                locationLabel:setAnchorPoint(ccp(0,0.5))
                --locationLabel:setPosition(ccp(cellWidth-150,height))
                locationLabel:setPosition(ccp(width,height/2+5))
                bgSprie:addChild(locationLabel,2)
            
                local time=enemyVo.time-base.serverTime
                if time<0 then
                    time=0
                end
                local timeStr=GetTimeStr(time)
                local countdownLabel=GetTTFLabel(getlocal("attackedTime",{timeStr}),25)
                countdownLabel:setAnchorPoint(ccp(0,0))
                countdownLabel:setPosition(ccp(width,10))
                bgSprie:addChild(countdownLabel,2)
                --self.refreshData.countdownTab[idx+1]={time=time,label=countdownLabel}
                self.refreshData.enemyTab[self.enemyTabIndex]={time=time,label=countdownLabel}
                self.enemyLineCount=self.enemyLineCount+1
                self.enemyTabIndex=self.enemyTabIndex+1
            elseif self.tanksSlotTab[self.travelLineCount]~=nil then  -- 出征
                local travelIdx = self.travelLineCount-1
                local rect = CCRect(0, 0, 50, 50);
                local capInSet = CCRect(20, 20, 10, 10)
                local function cellClick(hd,fn,idx)
                end
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight-5))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                backSprie:setTag(1000+travelIdx)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority((-(layerNum-1)*20-2))
                cell:addChild(backSprie,1)
                local nameStr;
                if self.tanksSlotTab[travelIdx+1].type>0 and self.tanksSlotTab[travelIdx+1].type<6 then
                    nameStr=getlocal("world_island_"..self.tanksSlotTab[travelIdx+1].type).." Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"
                    if G_getCurChoseLanguage()=="ar" then
                        nameStr=" Lv."..self.tanksSlotTab[travelIdx+1].level.."("..self.tanksSlotTab[travelIdx+1].targetid[1]..","..self.tanksSlotTab[travelIdx+1].targetid[2]..")"..getlocal("world_island_"..self.tanksSlotTab[travelIdx+1].type)
                    end
                else
                    nameStr=self.tanksSlotTab[travelIdx+1].tName.." Lv."..self.tanksSlotTab[travelIdx+1].level
                end
                
                local labName=GetTTFLabelWrap(nameStr,24,CCSizeMake(24*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                labName:setAnchorPoint(ccp(0,0.5));
                labName:setPosition(ccp(120,backSprie:getContentSize().height-35))
                backSprie:addChild(labName)
                            
                AddProgramTimer(backSprie,ccp(240,backSprie:getContentSize().height/2-20),9,12,getlocal("attckarrivade"),"TeamTravelBarBg.png","TeamTravelBar.png",11)
                local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
                self.tickSlotTab[travelIdx+1]=moneyTimerSprite;
                
                local cellTankSlot = self.tanksSlotTab[travelIdx+1]
                --判断如果不为采集满 并且不为协防已经到达那种 就显示正确的进度条
                if cellTankSlot.isGather~=3 and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
                    local lefttime,totaletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                    local per=(totaletime-lefttime)/totaletime*100
                    moneyTimerSprite:setPercentage(per);
                end
                
                local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
                
                local iconSp;
                --情况1 采集中的时候
                if cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
                
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName("IconOccupy.png")
                    iconOccupySp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconOccupySp,1)
                    iconSp:setTag(101);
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
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self:resetTabIndex()
                                        self.refreshData.tableView:reloadData() 
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)       
                                        enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                                    end
                                 end
                                socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)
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
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self:resetTabIndex()
                                        self.refreshData.tableView:reloadData()      
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                        enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                                    end
                                 end
                                socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)

                        end

                        
                    end
                    local backItem=GetButtonItem("IconReturnBtn.png","IconReturnBtn_Down.png","IconReturnBtn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(backMenu)
                --情况2 采集满的时候
                elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconOccupySp = CCSprite:createWithSpriteFrameName("IconOccupy.png")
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
                                local recordPoint=self.refreshData.tableView:getRecordPoint()
                                self:resetTabIndex()
                                self.refreshData.tableView:reloadData()
                                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.tanksSlotTab[travelIdx+1].targetid[1],y=self.tanksSlotTab[travelIdx+1].targetid[2]}})
                            end
                         end
                        socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)
                        
                    end
                    local backItem=GetButtonItem("IconReturnBtn.png","IconReturnBtn_Down.png","IconReturnBtn.png",backTouch,nil,nil,nil)
                    local backMenu=CCMenu:createWithItem(backItem)
                    backMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    backMenu:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(backMenu)
                --情况3 协防正在进行时
                elseif cellTankSlot.isHelp~=nil and cellTankSlot.bs==nil and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconAttackSp = CCSprite:createWithSpriteFrameName("IconAttack.png")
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
                                       
                                        for k,v in pairs(self.tickSlotTab) do
                                            v:removeFromParentAndCleanup(true)
                                            v=nil
                                        end
                                        --self.tickSlotTab={}
                                        --self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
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
                                local smallD=smallDialog:new()
                                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                             end
                         end
                    end
                    
                    local menuItem1 = GetButtonItem("BtnRight.png","BtnRight_Down.png","BtnRight_Down.png",touch1,10,nil,nil)
                        local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2));
                    menu1:setTouchPriority(-(layerNum-1)*20-2);
                    backSprie:addChild(menu1,3);

                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId))
                    lbPer:setString(getlocal("attckarrivade",{time}))

                --情况4 协防已经达到的时候
                elseif (cellTankSlot.isGather==4 or cellTankSlot.isGather==5) and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconDefenseSp = CCSprite:createWithSpriteFrameName("IconDefense.png")
                    iconDefenseSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconDefenseSp,1)
                    iconSp:setTag(105);
                    local strDefend=nil
                    if cellTankSlot.isGather==4 then
                        strDefend=getlocal("standbying")
                    elseif cellTankSlot.isGather==5 then
                        strDefend=getlocal("defensing")
                    end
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
                                local recordPoint=self.refreshData.tableView:getRecordPoint()
                                self:resetTabIndex()
                                self.refreshData.tableView:reloadData()
                                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                enemyVoApi:deleteEnemy(self.tanksSlotTab[travelIdx+1].targetid[1],self.tanksSlotTab[travelIdx+1].targetid[2])
                            end
                         end
                        socketHelper:troopBack(self.tanksSlotTab[travelIdx+1].slotId,serverBack)
                        
                    end
                    local backItem=GetButtonItem("IconReturnBtn.png","IconReturnBtn_Down.png","IconReturnBtn.png",backTouch,nil,nil,nil)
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
                                       
                                        for k,v in pairs(self.tickSlotTab) do
                                            v:removeFromParentAndCleanup(true)
                                            v=nil
                                        end
                                        self.tickSlotBG={}
                                        self.tickSlotTab={}
                                        self.tanksSlotTab={}
                                        self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self:resetTabIndex()
                                        -- 返航时加速结束，则刷新列表
                                        self.refreshData.tableView:reloadData()
                                        -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                  end
                            end
                         if self.tanksSlotTab[travelIdx+1]~=nil then
                                local cidSend=self.tanksSlotTab[travelIdx+1].slotId
                                socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack)
                         end
                        end
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                        
                        if leftTime>=0 then
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                             if needGemsNum>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                do return end
                             else
                                local smallD=smallDialog:new()
                                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                             end
                         end
                    end
                    
                    local menuItem1 = GetButtonItem("BtnRight.png","BtnRight_Down.png","BtnRight_Down.png",touch1,10,nil,nil)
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
                                  local retTb=G_Json.decode(tostring(data))
                                  --OBJDEF:decode(data)
                                  if base:checkServerData(data)==true then
                                       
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
                                        --更新邮件
                                        --G_updateEmailList(2)
                                  end
                            end
                            local cronidSend=self.tanksSlotTab[travelIdx+1].slotId
                            local targetSend=self.tanksSlotTab[travelIdx+1].targetid
                            local attackerSend=playerVoApi:getUid()

                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack)
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId)
                        
                        if leftTime>=0 then
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                             if needGemsNum>playerVoApi:getGems() then --金币不足
                                print("金币不足，请充值面板")
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                do return end
                             else
                                print("确定是否加速面板")
                                local smallD=smallDialog:new()
                                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                             end
                         end
                    end
                    
                    local menuItem1 = GetButtonItem("BtnRight.png","BtnRight_Down.png","BtnRight_Down.png",touch1,10,nil,nil)
                        local menu1 = CCMenu:createWithItem(menuItem1);
                    menu1:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
                    menu1:setTouchPriority(-(layerNum-1)*20-2)
                    backSprie:addChild(menu1,3)

                    local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[travelIdx+1].slotId))
                    iconSp=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    local iconAttackSp = CCSprite:createWithSpriteFrameName("IconAttack.png")
                    iconAttackSp:setPosition(getCenterPoint(iconSp))
                    iconSp:addChild(iconAttackSp,1)
                    iconSp:setTag(103)
                    lbPer:setString(getlocal("attckarrivade",{time}))
                end
                iconSp:setPosition(ccp(50,backSprie:getContentSize().height/2))
                backSprie:addChild(iconSp)
                self.tickSlotBG[travelIdx+1]=iconSp
                local function touch2()
                    if self.refreshData.tableView:getIsScrolled()==true then
                            do
                                return
                            end
                    end
                    local tankInfo = tankAttackInfoDialog:new()
                    local infoBg = tankInfo:init(self.tanksSlotTab[travelIdx+1],self.tanksSlotTab[travelIdx+1].troops,layerNum+1)                
                end
                local menuItem2 = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch2,11,nil,nil)
                local menu2 = CCMenu:createWithItem(menuItem2)
                menu2:setPosition(ccp(430,backSprie:getContentSize().height/2))
                menu2:setTouchPriority(-(layerNum-1)*20-2)
                backSprie:addChild(menu2,3)
                self.travelLineCount=self.travelLineCount+1
            elseif helpDefendVo~=nil then  -- 协防
                local function touch()
                end
                local bgName="panelItemBg.png"
                local capInSet = CCRect(20, 20, 10, 10)
                if helpDefendVo.status==2 then
                    bgName="CorpsLevel.png"
                    capInSet = CCRect(65, 25, 1, 1)
                end
                local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName(bgName,capInSet,touch)
                bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(bgSprie,1)
            
                local icon=CCSprite:createWithSpriteFrameName("IconHelp.png")
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(10,cellHeight/2-5))
                icon:setScaleX(0.75)
                icon:setScaleY(0.75)
                bgSprie:addChild(icon,2)
            
                local height=bgSprie:getContentSize().height-10
                local width=icon:getContentSize().width-10

                -- local nameStr=helpDefendVo.attackerName
                -- local nameLabel
                -- if helpDefendVo.islandType==6 then
                --     nameLabel=GetTTFLabel(getlocal("enemyComingPlayer",{nameStr}),28)
                -- else
                --     nameLabel=GetTTFLabel(getlocal("enemyComingIslands",{nameStr}),28)
                -- end
                local nameStr=helpDefendVo.name
                local nameLabel=GetTTFLabel(nameStr,28)
                nameLabel:setAnchorPoint(ccp(0,1))
                nameLabel:setPosition(ccp(width,height-10))
                bgSprie:addChild(nameLabel,2)
                nameLabel:setColor(G_ColorWhite)
                if self.refreshData.nameTab==nil then
                    self.refreshData.nameTab={}
                end
                self.refreshData.nameTab[idx+1]={nameLabel=nameLabel}
                
                --[[
                -- local locationLabel=GetTTFLabel(getlocal("city_info_coordinate")..":"..getlocal("city_info_coordinate_style",{helpDefendVo.place[1],helpDefendVo.place[2]}),25)
                local locationLabel=GetTTFLabel(getlocal("city_info_coordinate")..":"..getlocal("city_info_coordinate_style",{playerVoApi:getMapX(),playerVoApi:getMapY()}),25)   
                locationLabel:setAnchorPoint(ccp(0,0.5))
                --locationLabel:setPosition(ccp(cellWidth-150,height))
                locationLabel:setPosition(ccp(width,height/2+5))
                bgSprie:addChild(locationLabel,2)
                ]]
            
                local time=0
                if helpDefendVo.time then
                    time=helpDefendVo.time-base.serverTime
                end
                if time<0 then
                    time=0
                end
                local countdownLabel
                if helpDefendVo.status==2 then
                    countdownLabel=GetTTFLabel(getlocal("help_defending"),25)
                    nameLabel:setColor(G_ColorGreen2)
                    countdownLabel:setColor(G_ColorGreen2)
                else
                    if helpDefendVo.status==1 or (helpDefendVo.status==0 and time<=0) then
                        countdownLabel=GetTTFLabel(getlocal("coverWaitting"),25)
                    elseif (helpDefendVo.status==0 and time>0) then
                        local timeStr=GetTimeStr(time)
                        countdownLabel=GetTTFLabel(getlocal("coverArriving",{timeStr}),25)
                    end
                    countdownLabel:setColor(G_ColorWhite)
                end
                countdownLabel:setAnchorPoint(ccp(0,0))
                countdownLabel:setPosition(ccp(width,10+10))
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
                                    local infoDialog = helpDefenseInfoDialog:new()
                                    local infoBg = infoDialog:init(hdVo,layerNum+1,true) 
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
                                                local infoDialog1 = helpDefenseInfoDialog:new()
                                                local infoBg1 = infoDialog1:init(hdefendVo,layerNum+1,true)
                                            end                
                                        end
                                    end
                                end
                                socketHelper:troopGethelpdefense(hdVo.id,hdVo.uid,troopGetCallBack)
                            end
                        end
                    end
                end
                local menuItemInfo = GetButtonItem("BtnSetUp.png","BtnSetUp_Down.png","BtnSetUp_Down.png",touchInfo,tonumber(RemoveFirstChar(helpDefendVo.id)),nil,nil)
                local menuInfo = CCMenu:createWithItem(menuItemInfo)
                -- menuInfo:setPosition(ccp(cellWidth-menuItemInfo:getContentSize().width/2-20,cellHeight/2))
                menuInfo:setPosition(ccp(bgSprie:getContentSize().width-50,cellHeight/2))
                menuInfo:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(menuInfo,3)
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
    local cellWidth=self.bgLayer:getContentSize().width-40
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-130),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.refreshData.tableView,1)
    self.refreshData.tableView:setMaxDisToBottomOrTop(50)


    -- 关闭按钮触发事件
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,1)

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
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
        else
            self:resetTabIndex()
            -- local recordPoint=self.refreshData.tableView:getRecordPoint()
            -- 如果来袭清0，则重新刷新table
            self.refreshData.tableView:reloadData()
            -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                        self.refreshData.tableView:reloadData()
                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
        -- local recordPoint=self.refreshData.tableView:getRecordPoint()
        self.refreshData.tableView:reloadData()
        -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
        do
            return
        end

    end
    
    
    for k,v in pairs(self.tickSlotTab) do
        
        if self.tanksSlotTab[k].isGather==2 and self.tanksSlotTab[k].bs==nil then
            
            if self.tickSlotBG[k]:getTag()~=101 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
            if self.tickSlotBG[k]:getTag()~=103 then
                self.tickSlotBG={}
                self.tickSlotTab={}
                self.tanksSlotTab={}
                self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                self:resetTabIndex()
                local recordPoint=self.refreshData.tableView:getRecordPoint()
                self.refreshData.tableView:reloadData()
                self.refreshData.tableView:recoverToRecordPoint(recordPoint)
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per);
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            
            local time=GetTimeStr(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.tanksSlotTab[k].slotId))
            lbPer:setString(getlocal("attckarrivade",{time}))
            if lefttime<=0 then
                if self.tanksSlotTab[k].signState==1 then
                    --for k,v in pairs(self.tickSlotTab) do
                        --v:removeFromParentAndCleanup(true)
                        --v=nil
                    --end
                    self.tickSlotBG={}
                    self.tickSlotTab={}
                    self.tanksSlotTab={}
                    self.tanksSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
                    self:resetTabIndex()
                    -- local recordPoint=self.refreshData.tableView:getRecordPoint()
                    self.refreshData.tableView:reloadData()
                    -- self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
            local recordPoint=self.refreshData.tableView:getRecordPoint()
            self.refreshData.tableView:reloadData()
            self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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
                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                        self.refreshData.tableView:reloadData()
                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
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

function warEventDialog:resetTabIndex()
    self.enemyTabIndex = 1
    self.helpTabIndex = 1
    self.enemyLineCount = 1
    self.travelLineCount = 1
    self.helpLineCount = 1
end
