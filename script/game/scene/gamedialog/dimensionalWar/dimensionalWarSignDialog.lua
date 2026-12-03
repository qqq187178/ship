dimensionalWarSignDialog=commonDialog:new()

function dimensionalWarSignDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=layerNum
    nc.dimensionalWarTanks={{},{},{},{},{},{}}
    nc.dimensionalWarHero={0,0,0,0,0,0}
    nc.signBtn=nil
    nc.updateBtn=nil
    nc.type=33
    nc.currentShow=1

    return nc
end

--设置对话框里的tableView
function dimensionalWarSignDialog:initTableView()
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,G_VisibleSize.height-105))
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setPosition(ccp(10000,0))
    end
    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local status=dimensionalWarVoApi:getStatus()
        if dimensionalWarVoApi:isHadApply()==true and status~=10 and status~=11 then
            local fleetInfo=tankVoApi:getTanksTbByType(self.type)
            local isHasTroops=false
            for k,v in pairs(fleetInfo) do
                if v and v[1] and v[2] and v[2]>0 then
                    isHasTroops=true
                end
            end
            if isHasTroops==true then
                local isChangeFleet,costTanks=self:isChangeFleet()
                if isChangeFleet==true then
                    local function onConfirm()
                        local function saveCallback()
                            local function callback()
                                self:close()
                            end
                            self:saveHandler(fleetInfo,callback)
                        end
                        if costTanks and SizeOfTable(costTanks)>0 then
                            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,3)
                        else
                            saveCallback() 
                        end
                    end
                    local function onCancle()
                        self:close()
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
                else
                    self:close()
                end
            else
                local function sureHandler()
                    self:revertFleet()
                end
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("dimensionalWar_fleet_not_empty"),nil,self.layerNum+1,nil,sureHandler)
            end
        else
            self:close()
        end
    end
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2,close,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    local closeMune = CCMenu:createWithItem(closeBtnItem)
    closeMune:setTouchPriority(-(self.layerNum-1)*20-4)
    closeMune:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeMune)


    self:initFleet()
    self:initUI()
    self:initBtn()
end

function dimensionalWarSignDialog:initFleet()
    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.type
    self.dimensionalWarTanks=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn=G_addSelectTankLayer(type,self.bgLayer,self.layerNum,callback)
    self.dimensionalWarHero=G_clone(heroVoApi:getDimensionalWarHeroList())

    tankVoApi:setDimensionalWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
end

function dimensionalWarSignDialog:initUI()
    local serverTxtSp=G_addScale9Sp(self.bgLayer, ccp(15,G_textY), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(G_SW-30,100), {anchorCcp=ccp(0,0)} )
   
    local descTab={getlocal("dimensionalWar_sign_desc1"),getlocal("dimensionalWar_sign_desc2"),getlocal("dimensionalWar_sign_desc3",{userWarCfg.tankeTransRate}),getlocal("dimensionalWar_sign_desc4",{math.floor(userWarCfg.prepareTime/60)})}
    local colorTab={G_textColor,G_textColor2,G_textColor2,G_textColor2}
    local tabelLb = G_LabelTableView(CCSizeMake(serverTxtSp:getContentSize().width-50,serverTxtSp:getContentSize().height-20),descTab,G_t5,kCCTextAlignmentLeft,colorTab)
    tabelLb:setPosition(ccp(25,10))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(150)
    serverTxtSp:addChild(tabelLb,5)
end

function dimensionalWarSignDialog:initBtn()
    local function saveHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local status=dimensionalWarVoApi:getStatus()
        if status==10 or status==11 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dimensionalWar_set_fleet_desc"),30)
            do return end
        end

        local fleetInfo=tankVoApi:getTanksTbByType(self.type)
        local isHasTroops=false
        for k,v in pairs(fleetInfo) do
            if v and v[1] and v[2] and v[2]>0 then
                isHasTroops=true
            end
        end
        if isHasTroops==true then
            local function saveCallback()
                self:saveHandler(fleetInfo)
            end
            local isChangeFleet,costTanks=self:isChangeFleet()
            if isChangeFleet==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
            else
                if costTanks and SizeOfTable(costTanks)>0 then
                    smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,3)
                else
                    saveCallback()
                end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWarNoArmy"),30)
        end      
    end
    self.signBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-120,G_troopsBtnY), getlocal("allianceWar_sign"), G_UI_Btn5, G_UI_Btn5, saveHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6, childNum=5})

    self.updateBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-120,G_troopsBtnY), getlocal("dimensionalWar_change"), G_UI_Btn5, G_UI_Btn5, saveHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6, childNum=5})

    self:refreshBtn()
end

function dimensionalWarSignDialog:saveHandler(fleetInfo,callback)
    local function setinfoHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if dimensionalWarVoApi:isHadApply()==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_signup_success"),30)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
            end
            local type=self.type
            self.dimensionalWarTanks=G_clone(tankVoApi:getTanksTbByType(type))
            local heroList={0,0,0,0,0,0}
            if sData.data and sData.data.userwarhero then
                -- heroList=sData.data.userwarhero
                --不是直接赋值是因为后端返回结果是{},下面往heroVoApi中赋值完进行比较时会报错
                for k,v in pairs(sData.data.userwarhero) do
                    if v then
                        heroList[k]=v
                    end
                end
            end
            -- 下面两句分别设置，如果heroList={},那么setTroopsByTb直接将将领队列设置为{},
            --而setDimensionalWarHeroList会逐个位置进行判断，所以他们的格式最终不一样，在判断是否有改变时也会以为发生了改变
            heroVoApi:setTroopsByTb(heroList)
            heroVoApi:setDimensionalWarHeroList(heroList)
            self.dimensionalWarHero=G_clone(heroVoApi:getDimensionalWarHeroList())
            tankVoApi:setDimensionalWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
            
            -- 保存超级装备
            local equipId = superEquipVoApi:getTmpEquip()
            superEquipVoApi:setBattleEquip(self.type,equipId)

            local planePos = planeVoApi:getTmpEquip()
            planeVoApi:setBattleEquip(self.type,planePos)

            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)

            local aitroop=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(self.type, aitroop)

            GF_saveTemTroops(self.type)

            self:tick()
            dimensionalWarVoApi:setApplyTime(tonumber(sData.ts))
            self:refreshBtn()
            if callback then
                callback()
            end
        end
    end
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
        if hero then
            for k,v in pairs(hero) do
                if v and type(v)=="string" then
                    local heroArr=Split(v,"-")
                    if heroArr and heroArr[1] then
                        hero[k]=heroArr[1]
                    end
                end
            end
        end
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
    local planePos = planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local at=AITroopsFleetVoApi:getAITroopsTb()
    if equipId2 ~= -1 then 
        if dimensionalWarVoApi:isHadApply()==true then
            socketHelper:userwarApply(fleetInfo,hero,setinfoHandler,equipId2,planePos,equipSkillStr,at)
        else
            local applynum=dimensionalWarVoApi:getApplynum()
            if applynum>=userWarCfg.maxApplyNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage23310"),30)
            else
                socketHelper:userwarApply(fleetInfo,hero,setinfoHandler,equipId2,planePos,equipSkillStr,at)
            end
        end
    end
end

function dimensionalWarSignDialog:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.dimensionalWarTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.dimensionalWarHero,self.dimensionalWarTanks,self.type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)

    local isSameOther=GF_isChangeTroops(self.type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function dimensionalWarSignDialog:updateData()
    if self.dimensionalWarTanks then
        for k,v in pairs(self.dimensionalWarTanks) do
            if v and v[1] and v[2] then
                tankVoApi:setTanksByType(self.type,k,v[1],v[2])
            else
                tankVoApi:deleteTanksTbByType(self.type,k)
            end
        end
    end
    if self.dimensionalWarHero then
        heroVoApi:setDimensionalWarHeroList(G_clone(self.dimensionalWarHero))
    end
end

function dimensionalWarSignDialog:revertFleet()
    if self and self.bgLayer then
        self:updateData()
        G_updateSelectTankLayer(self.type,self.bgLayer,self.layerNum,self.currentShow)  
    end
end

--用户处理特殊需求,没有可以不写此方法
function dimensionalWarSignDialog:doUserHandler()

end

function dimensionalWarSignDialog:refreshBtn()
    if dimensionalWarVoApi:isHadApply()==true then
        self.signBtn:setVisible(false)
        self.signBtn:setEnabled(false)
        self.updateBtn:setVisible(true)
        self.updateBtn:setEnabled(true)
    else
        self.signBtn:setVisible(true)
        self.signBtn:setEnabled(true)
        self.updateBtn:setVisible(false)
        self.updateBtn:setEnabled(false)
    end
end

function dimensionalWarSignDialog:tick()

end

function dimensionalWarSignDialog:dispose()
    self:updateData()
    self.dimensionalWarTanks={{},{},{},{},{},{}}
    self.dimensionalWarHero={0,0,0,0,0,0}
    self.signBtn=nil
    self.updateBtn=nil
    self.currentShow=1
end




