alienWeaponTroopDialog=commonDialog:new()

function alienWeaponTroopDialog:new(tradeId,layerNum,isDisplay,useGems)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=layerNum -- 层级
     
    nc.tradeId=tradeId -- 贸易id，1~3为护航任务，大于三的为掠夺玩家id

    -- tank类型，35~37为护航舰队，38为掠夺舰队，39为探索部队
    if type(tradeId)=="string" then
        nc.troopType=38 
    elseif type(tradeId)=="number" then
        nc.troopType = 34+tradeId
        if tradeId>4 then -- 大于4，为探索海岛id=（tradeId-4）
            nc.troopType = 39 -- 部队类型  神秘探索
            nc.tradeId = nil
        end
    end
    nc.currentShow=1 -- 当前显示第几页  第一页：军舰  第二页：将领
    nc.alienWeaponTanks={{},{},{},{},{},{}} -- 军舰
    nc.alienWeaponHero={0,0,0,0,0,0} -- 将领
    nc.alienWeaponEquip = nil -- 超级装备s
    nc.alienWeaponPlane = nil -- 飞机
    nc.isDisplay=isDisplay -- 是否只显示，不可点击
    nc.useGems = useGems or 0 -- 当前需要消费的钻石数(仅掠夺使用)
    return nc
end

--设置对话框里的tableView
function alienWeaponTroopDialog:initTableView()
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    -- 设置舰队
    self:initFleet()
    -- 初始化攻击按钮
    self:initBtn()
end

function alienWeaponTroopDialog:initFleet()
    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.troopType
    if self.troopType~=38 and self.troopType~=39 and self.isDisplay~=true then
        tankVoApi:clearTanksTbByType(self.troopType)
        heroVoApi:deleteAlienWeaponTroopsByIndex(self.tradeId)
        superEquipVoApi:setBattleEquip(self.troopType,nil)
        planeVoApi:setBattleEquip(self.troopType,nil)
    end
    self.alienWeaponTanks=G_clone(tankVoApi:getTanksTbByType(self.troopType))
    -- 海域探索
    self.maxPowerBtn=G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,callback,nil,nil,self.isDisplay,G_SH - 165)
    self.alienWeaponHero=G_clone(heroVoApi:getAlienWeaponHeroList())
    tankVoApi:setAlienWeaponTempTanks(G_clone(tankVoApi:getTanksTbByType(self.troopType)))
end

function alienWeaponTroopDialog:initBtn()
    local function saveHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 获取护航设置的舰队
        local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
        local isHasTroops=false
        for k,v in pairs(fleetInfo) do
            if v and v[1] and v[2] and v[2]>0 then
                isHasTroops=true
            end
        end
        if isHasTroops==true then
            local hTb=nil
            if heroVoApi:isHaveTroops()  then
                hTb = heroVoApi:getMachiningHeroList(fleetInfo)
            end
            local equipId = superEquipVoApi:getTmpEquip()
            local planePos = planeVoApi:getTmpEquip()
            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            local aitroops
            if AITroopsFleetVoApi:isHaveAITroops() then
                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                aitroops = AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
            end
            local troopInfo = {id=self.tradeId,fleetinfo=fleetInfo,hero=hTb,equip=equipId,plane=planePos,sequipSkill=equipSkillStr,at=aitroops}
            troopInfo=GF_reqAddTroops(troopInfo,self.troopType)
            -- 掠夺玩家
            if self.troopType==38 then

                -- 掠夺玩家存储
                heroVoApi:setAlienWeaponRobHeroList(hTb)
                superEquipVoApi:setBattleEquip(self.troopType,equipId)
                planeVoApi:setBattleEquip(self.troopType,planePos)
                AITroopsFleetVoApi:setAITroopsByType(self.troopType, aitroop)
                GF_saveTemTroops(self.troopType)
                -- 掠夺玩家
                local function robCallBack(flag,data)
                    if flag==true then
                        if self.useGems>0 then
                            --扣除钻石
                            playerVoApi:setGems(playerVoApi:getGems()-self.useGems)
                        end
                    else
                        -- 数据异常
                        if data and data.ret==-1 then 
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_refresh_rob_list_error"),nil,self.layerNum+1)
                        end
                    end
                    if data and data.ret~=-1 then
                        alienWeaponTradeVoApi:setRobQueueTime(nil)
                        local function requestCallBack()
                            eventDispatcher:dispatchEvent("alienWeapon.rob.refresh")
                            self:close()
                        end
                        alienWeaponTradeVoApi:requestRobData(requestCallBack)
                    end
                end
                -- 如果需要
                if self.useGems>0 then
                    troopInfo.gems=self.useGems
                end
                local troopsTb = GF_reqAddTroops(troopInfo,self.troopType)
                alienWeaponTradeVoApi:attackRob(robCallBack,troopsTb)
            elseif self.troopType==39 then -- 神秘探索
                local function attackBossCallBack()
                    eventDispatcher:dispatchEvent("alienWeapon.island.refresh")
                    self:close()
                end
                local troopsTb = GF_reqAddTroops(troopInfo,self.troopType)
                alienWeaponExploreVoApi:exploreBossBattle(attackBossCallBack,troopsTb)
            else
                -- 购买护航出征队列
                local gemsCost = alienWeaponTradingCfg.tradeNumCost[alienWeaponTradeVoApi:getTradingTaskNum()+1]
                -- 护航出征
                local function taskHandler()
                    if alienWeaponTradeVoApi:checkOldTradeStatus(0) ~= 0 then
                        do return end
                    end
                    local function taskCallBack()
                        if gemsCost>0 then
                            --扣除钻石
                            playerVoApi:setGems(playerVoApi:getGems()-gemsCost)
                        end
                        eventDispatcher:dispatchEvent("alienWeapon.trade.refresh",{id=self.tradeId})
                        self:close()
                    end
                    if gemsCost>0 then
                        troopInfo.gems=gemsCost
                    end
                    alienWeaponTradeVoApi:attackTrade(taskCallBack,troopInfo)
                end
                -- 判断免费队列
                if gemsCost and gemsCost>0 then
                    local function onConfirm()
                        -- 判断钻石是否足够
                        local needGem = gemsCost - playerVoApi:getGems()
                        if needGem>0 then
                            GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+2,gemsCost)
                        else
                            taskHandler()
                        end
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_task_not_free",{gemsCost}),nil,self.layerNum+2)
                else
                    taskHandler()
                end
            end
        else
            -- 提示没有设置舰队
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWarNoArmy"),30)
        end      
    end
    local btnName = getlocal("alienWeapon_trade")
    if self.troopType==38 then
        btnName = getlocal("help4_t3_t3")
    elseif self.troopType==39 then
        btnName = getlocal("attackGo")
    end

    local protectMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), btnName, G_UI_Btn5, G_UI_Btn5, saveHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6})

    -- 阵型按钮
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
        end
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopType,self.currentShow,self.bgLayer)
    end

    local formationMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6})

    -- 展示界面  不显示功能按钮
    if self.isDisplay==true then
        protectMenu:setVisible(false)
        protectMenu:setPosition(ccp(9999,0))
        
        formationMenu:setVisible(false)
        formationMenu:setPosition(ccp(9999,0))
    end

    -- 说明按钮
    local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.troopType==39 then
            smallDialog:showAlienWeaponBossDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1)
        else
            local td=smallDialog:new()
            local str1 = getlocal("alienWeapon_troop_info_tab_1")
            local str2 = getlocal("alienWeapon_troop_info_tab_2")
            local tabStr = {" ",str2,str1," "}
            if self.troopType==38 then
                str1 = getlocal("alienWeapon_troop_info_tab_4")
                tabStr = {" ",str1," "}
            end 

            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    infoItem:setScale(0.86)
    local infoMenu=CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(ccp(infoItem:getContentSize().width/2+15,G_textY+20))
    infoMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(infoMenu)

    local infoStr = getlocal("alienWeapon_troop_info_1",{base.plane==1 and (getlocal("and_text")..getlocal("plane")) or ""})
    if self.troopType==38 then
        infoStr = getlocal("alienWeapon_troop_info_2")
    elseif self.troopType==39 then
        infoStr = getlocal("alienWeapon_troop_info_3")
    end
    local infoLb = GetTTFLabelWrap(infoStr,G_textFSize,CCSizeMake(G_SW-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    infoLb:setAnchorPoint(ccp(0,0.5))
    infoLb:setPosition(ccp(90,G_textY+20))
    self.bgLayer:addChild(infoLb,1)

end

--用户处理特殊需求,没有可以不写此方法
function alienWeaponTroopDialog:doUserHandler()

end

function alienWeaponTroopDialog:tick()

end

function alienWeaponTroopDialog:dispose()

    heroVoApi:clearTroops()
    AITroopsFleetVoApi:clearAITroops()

    if self.troopType==39 then
        tankVoApi:clearTanksTbByType(self.troopType)
        heroVoApi:clearAlienWeaponExploreTroops()
        superEquipVoApi:setBattleEquip(self.troopType,nil)
        planeVoApi:setBattleEquip(self.troopType,nil)
        mechaTroopsVoApi:setMechaId(self.troopType, nil)
    end

    self.alienWeaponTanks={{},{},{},{},{},{}}
    self.alienWeaponHero={0,0,0,0,0,0}
    self.alienWeaponEquip=nil
    self.alienWeaponPlane=nil
    self.currentShow=1
    self.layerNum=nil
    self.troopType=nil
    self.isDisplay=nil
    self.useGems = 0
end




