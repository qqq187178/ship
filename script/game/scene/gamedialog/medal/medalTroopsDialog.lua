--指挥官勋章副本派兵界面
medalTroopsDialog=commonDialog:new()

function medalTroopsDialog:new(chapterIndex,challengeIndex,fubenType,dotype,callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.chapterIndex = chapterIndex
    nc.challengeIndex = challengeIndex
    nc.fubenType = fubenType
    nc.dotype = dotype -- 1 进攻  2 扫荡
    nc.tankType = 42

    nc.isShowTank=1
    nc.callFun=callFun

    return nc
end


--设置对话框里的tableView
function medalTroopsDialog:initTableView()
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
    -- self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,G_VisibleSize.height-105))

    self.panelLineBg:setVisible(false)

    self:initTab1Layer();
    local function listener(event,data)
      self:onTroopsChange()
    end
    self.listener = listener
    eventDispatcher:addEventListener("medal.troops.change",listener)
end
function medalTroopsDialog:initTab1Layer()
    local function changeHandler(flag)
        self.isShowTank=flag+1
    end
    G_addSelectTankLayer(self.tankType,self.bgLayer,self.layerNum,changeHandler)

    local repairLb=GetTTFLabelWrap(getlocal("medal_fuben_repair"),G_t4,CCSizeMake(G_VisibleSizeWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    repairLb:setAnchorPoint(ccp(0.5,0.5))
    repairLb:setPosition(ccp(G_VisibleSizeWidth/2,G_SH-120))
    self.bgLayer:addChild(repairLb)
    
    
    local descLb=GetTTFLabelWrap(getlocal("medal_fuben_desc2",{0,0}),G_textSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(130,G_textY+30))
    descLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_textColor)
    descLb:setTag(88)

    self:onTroopsChange()

    if self.dotype == 1 then
        local function touchFight()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.oneClicked ~= nil then
                do
                    return
                end
            end
            local timesIsEnough=true
            if medalVoApi:getLeftFuBenNum()==0 then
                timesIsEnough=false
            end
            if timesIsEnough==false then
                do return end
            end

            local tab=tankVoApi:getTanksTbByType(self.tankType)

            local function serverResponse(fn,data)
                G_cancleLoginLoading()
                local cresult,retTb=base:checkServerData(data)
                if cresult==true then
                    if retTb and retTb.data and retTb.data.schallenge then
                        medalVoApi:resetFubenAcData(retTb.data.schallenge)
                    end
                    if self.callFun then
                        self.callFun()
                    end
                    battleScene:initData(retTb)
                    self:close(false)
                end
            end

            local isEableAttack=true
            local num=0;
            for k,v in pairs(tab) do
                if SizeOfTable(v)==0 then
                    num=num+1;
                end
            end
            if num==6 then
                isEableAttack=false
            end

            if isEableAttack==false then
                local function addFlicker()
                end
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needFleet"),nil,self.layerNum+1,nil,addFlicker)
            else--向服务器发送请求
                 local retTb={}
                 for kk=1,6 do
                    if tab[kk]~=nil then
                        retTb[kk]=tab[kk] 
                    else
                        retTb[kk]={}
                    end
                 end

                 local hTb=nil
                 local equipId = superEquipVoApi:getTmpEquip()
                 local planePos=planeVoApi:getTmpEquip()
                 if heroVoApi:isHaveTroops() then
                    hTb = heroVoApi:getMachiningHeroList(retTb)
                 end
                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                local t1 = {defender=self.challengeIndex,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos, at=aiTb}
                t1=GF_reqAddTroops(t1,self.tankType)
                G_showLoginLoading()
                if self.fubenType == 0 then
                    t1.cid = "c"..self.chapterIndex
                    socketHelper:medalStartBattle(t1,serverResponse) -- 普通关卡
                else
                    socketHelper:medalStartBattleForAc(t1,serverResponse)--活动副本
                end
            end
        end
        G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("attackGo"), G_UI_Btn5, G_UI_Btn5, touchFight, {anchorCcp=ccp(0.5, 0.5), touchNum=6})

    else
        local afterCallBack = self.callFun
        local function startRaid(times,repairType,isElite,heroEquipExploreId,medalData)
            if medalData and SizeOfTable(medalData) == 3 then
                local function serverResponse(fn,data)
                    G_cancleLoginLoading()
                    local cresult,sData=base:checkServerData(data)
                    if cresult==true and sData.data and sData.data.report then     
                        local title=getlocal("elite_challenge_raid_btn")
                        local content={}
                        local lbColor={}
                        if sData.data.schallenge then
                            medalVoApi:resetFubenAcData(sData.data.schallenge)
                        end

                        local repair = sData.data.repair

                         --response.data.overflag=0 正常完成  -1能量不够 -2兵力不够
                        local endFlag = sData.data.overflag

                        local rewardTab = sData.data.report
                        
                        if rewardTab and SizeOfTable(rewardTab)>0 then
                            local index = 1
                            for k,v in pairs(rewardTab) do
                                local contentN={}
                                local lbColorN={}
                                if v and v.r then
                                    if type(v.r) == "table" then
                                        local awardTab=FormatItem(v.r)
                                        local showStr=getlocal("challenge_raid_desc",{index})
                                        table.insert(contentN,showStr)
                                        table.insert(lbColorN,G_ColorWhite)
                                        table.insert(contentN,awardTab)
                                        table.insert(lbColorN,G_ColorWhite)

                                    elseif v.r == -1 then
                                        table.insert(contentN,getlocal("challenge_raid_fail",{index}))
                                        table.insert(lbColorN,G_ColorRed)
                                    end
                                end

                                if v and v.attach then
                                    if type(v.attach) == "table" then
                                        local totalNeedrepair = 0
                                        for k1,v1 in pairs(v.attach) do
                                            local tName = ""
                                            local tCfg = tankCfg[tonumber(RemoveFirstChar(k1))] 
                                            if tCfg then
                                                tName = getlocal(tCfg.name)
                                            end

                                            local repairStr
                                            if v1.needrepair and tonumber(v1.needrepair) > 0 then
                                                if v1.repaired == nil then
                                                    repairStr = getlocal("challenge_raid_repairDes2",{tName,v1.needrepair})
                                                else
                                                    if repair == nil then           
                                                        repairStr = getlocal("challenge_raid_repairDes2",{tName,v1.needrepair})
                                                    else 
                                                        local costStr
                                                        if repair == "glodCost" then
                                                            costStr=getlocal("money")
                                                        elseif repair == "gemCost" then
                                                            costStr=getlocal("gem")
                                                        end
                                                        repairStr = getlocal("challenge_raid_repairDes1",{tName,v1.needrepair,v1.repaired,costStr,v1.repaircost})
                                                    end
                                                end
                                                table.insert(contentN,repairStr)
                                                table.insert(lbColorN,G_ColorGreen)
                                            end
                                            totalNeedrepair = totalNeedrepair + v1.needrepair
                                        end
                                        if totalNeedrepair == 0 then
                                            local repairStr = getlocal("challenge_raid_repairDes3")
                                            table.insert(contentN,repairStr)
                                            table.insert(lbColorN,G_ColorGreen)
                                        end
                                    else
                                        local repairStr = getlocal("challenge_raid_repairDes3")
                                        table.insert(contentN,repairStr)
                                        table.insert(lbColorN,G_ColorGreen)
                                    end
                                end

                                table.insert(content,contentN)
                                table.insert(lbColor,lbColorN)

                                index = index + 1
                            end
                        end
                       
                        local nextNum = 0
                        local endRaidStr=""
                        if endFlag==-2 then
                            endRaidStr=getlocal("medal_fuben_raid_noBoat")
                            table.insert(lbColor,G_ColorRed)
                        elseif endFlag==-1 then
                            endRaidStr=getlocal("medal_fuben_raid_noTimes")
                            table.insert(lbColor,G_ColorRed)
                        else
                            endRaidStr=getlocal("medal_fuben_raid_complete")
                            table.insert(lbColor,G_ColorWhite)
                            nextNum = times
                        end
                        table.insert(content,endRaidStr)

                        smallDialog:showECRaidDialog(title,content,true,self.layerNum+1,lbColor,startRaid,true,{type = 1,num = nextNum,repairType = repairType,isElite = isElite,heroEquipExploreId = heroEquipExploreId,medalData = medalData})
                        if self then
                            if afterCallBack then
                                afterCallBack()
                            end
                            self:close(false)
                        end
                    end
                end

                local t1={defender = medalData[3], num=times}
                G_showLoginLoading()
                if medalData[1] == 0 then
                    t1.cid = "c"..medalData[2]
                    socketHelper:medalStartRaid(t1,serverResponse)
                else
                    socketHelper:medalStartRaidForAc(t1,serverResponse)
                end
            end
        end
        local function touchRaid()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.oneClicked ~= nil then
                do
                    return
                end
            end

            if newGuidMgr:isNewGuiding()==true then
                do
                   return
                end
            end

            -- local vip = playerVoApi:getVipLevel()
            -- if playerVoApi:getVipLevel()<3 then
            --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("challenge_raid_VipLimit",{3}),30)
            --     do 
            --         return 
            --     end
            -- end

            local isTimesEnought = true
            if medalVoApi:getLeftFuBenNum() == 0 then
                isTimesEnought = false
            end

            if isTimesEnought == false then
                do return end
            end
 
            local function closeRaid()
                self.oneClicked = nil
            end
            self.oneClicked = true
            smallDialog:showChallageRaidDialog(self.chapterIndex,self.challengeIndex,self.layerNum+1,startRaid,closeRaid,nil,nil,{self.fubenType,self.chapterIndex,self.challengeIndex})
        end
        G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("elite_challenge_raid_btn"), G_UI_Btn5, G_UI_Btn5, touchRaid, {anchorCcp=ccp(0.5, 0.5), touchNum=6})
    end
    

    local function showInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local detailData=medalVoApi:getFuBenDetailData(self.chapterIndex,self.challengeIndex,self.fubenType)
        smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),nil,nil,nil,detailData)
    end

    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(80,G_textY+30))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn,3)
    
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.tankType,self.isShowTank,self.bgLayer)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6})
end


function medalTroopsDialog:onTroopsChange()
    if(self.bgLayer and self.bgLayer:getChildByTag(88))then
        local descLb=tolua.cast(self.bgLayer:getChildByTag(88),"CCLabelTTF")
        local tab=tankVoApi:getTanksTbByType(self.tankType)
        local typeNum = 0
        if tab then
            local typeTb={}
            for k,v in pairs(tab) do
                if SizeOfTable(v) > 0 and v[2] > 0 then
                    local tankType = "t"..tankCfg[v[1]].type
                    if typeTb[tankType] == nil then
                        typeTb[tankType] = 1
                        typeNum = typeNum + 1
                    end
                end
            end
        end
        descLb:setString(getlocal("medal_fuben_desc2",{typeNum,typeNum * medalVoApi:getNPCDecrease()}))
    end
end

function medalTroopsDialog:tick()
    if base.switchBoom==1 and base.boomTroops==1 then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(3)}))
            end
            -- 繁荣度提升带兵量
            local boomTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
            -- 检测带兵量是否变化
            G_checkTroopsChanged(3,self.bgLayer,self.layerNum+1)
            -- print("~~~~~~~~~~~~tick: ", totalTroopsNumLb, boomTroopsNumLb, self.bgLayer)
        end
    end
end


function medalTroopsDialog:dispose()
    eventDispatcher:removeEventListener("medal.troops.change",self.listener)
    self.listener = nil
    superEquipVoApi:setBattleEquip(self.tankType,superEquipVoApi:getTmpEquip())
    planeVoApi:setBattleEquip(self.tankType,planeVoApi:getTmpEquip())
    heroVoApi:clearTroops()

    self.chapterIndex = nil
    self.challengeIndex = nil
    self.fubenType = nil
    self.dotype= nil
    self.tankType = nil
    self.isShowTank=nil
    self.callFun=nil
    self.oneClicked = nil
    self=nil
end
