tankStoryDialog=commonDialog:new()

function tankStoryDialog:new(storyId,fubenId,usePropTab,ecId,eliteId,heroEquipData,isBossFu,callFun,params)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bid=bid
    nc.leftBtn=nil
    nc.expandIdx={}
    nc.myLayerTab1=nil
    
    nc.playerTab2=nil
    nc.myLayerTab2=nil

    nc.playerTab3=nil
    nc.myLayerTab3=nil

    nc.storyId=storyId
    nc.addBtn=nil

    nc.fubenId=fubenId
    nc.usePropTab=usePropTab

    nc.ecId=ecId
    nc.isShowTank=1

    nc.eliteStoryId = eliteId
    
    nc.equipSid = nil
    nc.callBack = nil
    nc.callFun=callFun
    if heroEquipData then
        nc.equipSid=heroEquipData[1]      --装备探索关卡id
        nc.callBack=heroEquipData[2]      --回调函数
    end
    nc.isBossFu=isBossFu or false -- 军团副本boss
    nc.params = params or {} -- 参数集合
    return nc
end

--设置或修改每个Tab页签
function tankStoryDialog:resetTab()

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
function tankStoryDialog:initTableView()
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
    --self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setTableViewTouchPriority(1)
    self.tv:setPosition(ccp(30000,30))
    --self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
    self.myLayerTab1=CCLayer:create();
    self.bgLayer:addChild(self.myLayerTab1)
    self:initTab1Layer();
    require "luascript/script/game/scene/gamedialog/warDialog/tankDialogTab2"
    self.playerTab2=tankDialogTab2:new()
    self.myLayerTab2=self.playerTab2:init(self,2,self.layerNum)
    self.bgLayer:addChild(self.myLayerTab2);
    self.myLayerTab2:setPosition(ccp(999333,0))
    self.myLayerTab2:setVisible(false)
    
    require "luascript/script/game/scene/gamedialog/warDialog/tankDialogTab3"
    self.playerTab3=tankDialogTab3:new()
    self.myLayerTab3=self.playerTab3:init(self.layerNum)
    self.bgLayer:addChild(self.myLayerTab3);
    self.myLayerTab3:setPosition(ccp(999333,0))
    self.myLayerTab3:setVisible(false)

   --  if playerVoApi:getPlayerLevel()<=15 and newGuidMgr:isNewGuiding()==false then
   --     local function showTip()
   --          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("needFleet"),G_textSize,getCenterPoint(sceneGame))
   --      end
   --     local delayTime = CCDelayTime:create(0.5);
   --     local fc= CCCallFunc:create(showTip)
   --     local acArr=CCArray:create()
   --     acArr:addObject(delayTime)
   --     acArr:addObject(fc)
   --     local seq=CCSequence:create(acArr)
   --     self.bgLayer:runAction(seq)
   -- end

   if self.fubenId and tonumber(self.fubenId)>0 or (self.isBossFu and self.isBossFu==true)then
       G_AllianceDialogTb["tankStoryDialog"]=self
   end

end
function tankStoryDialog:initTab1Layer()
    local function changeHandler(flag)
        self.isShowTank=flag+1
    end
    local needShowRaid = false
    if (self.storyId and ((base.raid==1 and self.eliteStoryId==nil) or (base.elitePointRaid==1 and self.eliteStoryId~=nil))) or self.equipSid then
        needShowRaid = true
        --关卡战斗
        G_addSelectTankLayer(3,self.myLayerTab1,self.layerNum,changeHandler,nil,4,nil,nil,{guide=true,idx=self.storyId})
    else
        G_addSelectTankLayer(3,self.myLayerTab1,self.layerNum,changeHandler,nil,nil,nil,nil,{guide=true,idx=self.storyId})
    end
    
    local tHeight = G_VisibleSize.height-260

    
    
    local stid=1
    if self.storyId or self.equipSid then
        --local defLbNum = GetTTFLabel(getlocal("showDefenceFleetText"),26);
        local str;
        if self.storyId then
            stid=self.storyId-10000
            local stageName = "sample_stage_"
            if self.eliteStoryId~=nil then
                stageName = "elite_stage_"
            end
            if stid<10 then
                str=stageName.."00"..stid
            elseif stid>=10 and stid<100 then
                str=stageName.."0"..stid
            elseif stid>=100 then
                str=stageName..stid
            end
        elseif self.equipSid then
            str = "equip_explore_des_"..self.equipSid
        end

        G_addWrapLb(self.myLayerTab1, ccp(130,G_textY+20), getlocal(str), G_textFSize, 500, {anchorCcp=ccp(0,0.5)})
    end
    
    local function touchFight()
        if newGuidMgr:checkIfTouchFight()==false then
            do
                return
            end
        end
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
        local energyIsEnough=true
        if self.fubenId and self.fubenId>0 then
        elseif self.isBossFu and self.isBossFu==true then
        elseif self.ecId and self.ecId>0 then
            if accessoryVoApi:energyIsEnough()==false then
                energyIsEnough=false
            end
        elseif self.eliteStoryId~=nil then
            local needEnergy = 2
            if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.consumeEnergy then
                needEnergy = elitePointCfg.commonCfg.consumeEnergy
            end
            if playerVoApi:getEnergy()<needEnergy then
                -- 如果精英关卡能量不足2
                energyIsEnough = false
            end
        elseif playerVoApi:getEnergy()==0 then
            energyIsEnough=false
        end
        if energyIsEnough==false then
            local function buyEnergy()
                    G_buyEnergy(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
            do
                return
            end
        end
        

        local tab=tankVoApi:getTanksTbByType(3)

        local function serverResponse(fn,data)
            G_cancleLoginLoading()
            local cresult,retTb=base:checkServerData(data)
            if cresult==true then
                if newGuidMgr:isNewGuiding()==true then
                    if newGuidMgr.waitSkip == nil then
                        print("新手引导：设置战力后点击进攻返回战斗结果")
                        newGuidMgr:toNextStep()--新手引导（点击进攻返回结果后）
                        battleScene:initData(retTb)
                        self:close(false)
                    end
                else
                    if retTb and retTb.data and retTb.data.challenge and chapterTaskVoApi then
                        chapterTaskVoApi:addTaskProgressByType("jq3")
                    end
                    battleScene:initData(retTb)
                    self:close(false)
                end
            end
        end

        local function achallengeBattleCallback(fn,data)
            local cresult,retTb=base:checkServerData(data)
            if cresult==true then
                retTb.isFuben=true
                battleScene:initData(retTb)

                if self.usePropTab and SizeOfTable(self.usePropTab)>0 then
                    for k,v in pairs(self.usePropTab) do
                        local pid=tonumber(k) or tonumber(RemoveFirstChar(k))
                        bagVoApi:useItemNumId(pid,tonumber(v))
                    end
                end

                local isAddAexp=true
                if retTb.data.alliData then
                    if retTb.data.alliData.alliance then
                        isAddAexp=false
                        local aData=retTb.data.alliData.alliance
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance then
                          local aid=selfAlliance.aid
                          local uid=playerVoApi:getUid()
                          
                          allianceVoApi:apointRefreshData(2,aData)

                          if aData.level and aData.level_point then
                              allianceVoApi:setAllianceLevel(tonumber(aData.level))
                              allianceVoApi:setAllianceExp(tonumber(aData.level_point))

                              local params={uid,nil,nil,0,tonumber(aData.level),tonumber(aData.level_point),-1}
                              chatVoApi:sendUpdateMessage(9,params,aid+1)
                          end

                          if aData.skills then
                              for k,v in pairs(aData.skills) do
                                  if v and tonumber(v[1]) and tonumber(v[2]) then
                                      local skillId=tonumber(k) or tonumber(RemoveFirstChar(k))
                                      allianceSkillVoApi:setSkillLevel(skillId,tonumber(v[1]))
                                      allianceSkillVoApi:setSkillExp(skillId,tonumber(v[2]))
                                      
                                      local params={uid,nil,nil,skillId,tonumber(v[1]),tonumber(v[2]),-1}
                                      chatVoApi:sendUpdateMessage(9,params,aid+1)
                                  end
                              end
                          end

                        end
                    end
                end

                if retTb.data.report.r then
                    local awardTab=FormatItem(retTb.data.report.r)
                    if awardTab and SizeOfTable(awardTab)>0 then
                        for k,v in pairs(awardTab) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,isAddAexp)
                        end
                    end
                end
            
                if retTb.data.report.w then
                    if self.fubenId and self.fubenId>0 and tonumber(retTb.data.report.w)==1 then
                        allianceFubenVoApi:setKillCount(self.fubenId)

                        local isNotice=false
                        local fubenVo=allianceFubenVoApi:getFuben()
                        local oldUnlockId=1
                        if fubenVo and fubenVo.unlockId and fubenVo.unlockId>0 then
                            oldUnlockId=fubenVo.unlockId-1
                        end
                        allianceFubenVoApi:getMaxFubenNum()
                        if tonumber(oldUnlockId)==tonumber(self.fubenId) or tonumber(self.fubenId)==allianceFubenVoApi:getMaxFubenNum() then
                            isNotice=true
                        end

                        local chapterCfg=allianceFubenVoApi:getChapterCfg()
                        local sectionCfg=allianceFubenVoApi:getSectionCfg()
                        local chapter          
                        for k,v in pairs(chapterCfg) do
                            if self.fubenId==k*v.maxNum then
                                chapter=tonumber(k)
                                if k==4 then
                                    isNotice=true
                                end
                            end
                        end
                        if isNotice==true and chapter and sectionCfg[self.fubenId] then
                            local chapterName=sectionCfg[self.fubenId].name
                            local selfAlliance=allianceVoApi:getSelfAlliance()
                            if selfAlliance and selfAlliance.name then
                                local nameData={key=chapterName,param={}}
                                local chatData={selfAlliance.name,G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),chapter,nameData}
                                -- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage7",chatData))
                                local message={key="chatSystemMessage7",param=chatData}
                                chatVoApi:sendSystemMessage(message)
                            end
                        end

                    end
                end
                allianceFubenVoApi:setAttackCount()
                allianceFubenVoApi:setAllFlag()
                if chapterTaskVoApi then
                    chapterTaskVoApi:addTaskProgressByType("jq15",1)
                end

                self:close(false)
            else
                if retTb and retTb.ret==-8040 then
                    local function achallengeGetCallback(fn1,data1)
                        local ret1,sData1=base:checkServerData(data1)
                        if ret1==true then

                            if self and self.bgLayer then
                                local function callbackFunc()
                                    local chapterCfg=allianceFubenVoApi:getChapterCfg()
                                    local minsid
                                    local maxsid   
                                    for k,v in pairs(chapterCfg) do
                                        if self.fubenId>(k-1)*v.maxNum and self.fubenId<=k*v.maxNum then
                                            minsid=(k-1)*v.maxNum+1
                                            maxsid=k*v.maxNum
                                        end
                                    end
                                    if minsid and maxsid then
                                        local function achallengeListCallback(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then
                                                allianceFubenVoApi:setAllFlag()
                                                self:close(false)
                                            end
                                        end
                                        socketHelper:achallengeList(minsid,maxsid,achallengeListCallback)
                                    end
                                end

                                local delay=CCDelayTime:create(0.5)
                                local callFunc=CCCallFuncN:create(callbackFunc)
                                local acArr=CCArray:create()
                                acArr:addObject(delay)
                                acArr:addObject(callFunc)
                                local seq=CCSequence:create(acArr)
                                self.bgLayer:runAction(seq)
                            end

                        end
                    end
                    socketHelper:achallengeGet(achallengeGetCallback)
                end
            end
        end
        --军团副本中攻打boss副本处理
        local function allianceBossBattleCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local dataKey="lastChallengeFleet@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                CCUserDefault:sharedUserDefault():setStringForKey(dataKey,G_Json.encode(fleetInfo))
                CCUserDefault:sharedUserDefault():flush()
                local destoryPaotou={}
                if sData.data and sData.data.allianceboss then
                    local oldHp=sData.data.allianceboss[5]
                    local bossHp=sData.data.allianceboss[2]-sData.data.allianceboss[3]
                    destoryPaotou=allianceFubenVoApi:getDestoryPaotouByHP(bossHp,oldHp)
                    local params={}
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance then
                        local aid=selfAlliance.aid
                        local uid=playerVoApi:getUid()
                        params.uid=uid
                        if sData.data.allianceboss[3] then
                            params.damage=sData.data.allianceboss[3]
                        end
                        if sData.data.allianceboss[4] then
                            params.lastKillTime=sData.data.allianceboss[4]
                        end
                        params.isKill=0
                        if destoryPaotou and type(destoryPaotou)=="table" and SizeOfTable(destoryPaotou)>0 then
                            local isKill=false
                            local paotouCfg=allianceFubenVoApi:getTankPaotouCfg()
                            for k,v in pairs(destoryPaotou) do
                                if tonumber(paotouCfg[v])==6 then
                                    isKill=true
                                end
                            end
                            if isKill==true then
                                allianceFubenVoApi:setAllianceBossKilCount()
                                params.isKill=1
                                allianceFubenVoApi:setAllFlag()
                            end
                        end
                        chatVoApi:sendUpdateMessage(39,params,aid+1)
                    end      
                end
                local isAddAexp=true
                if sData.data.alliData then
                    if sData.data.alliData.alliance then
                        isAddAexp=false
                        local aData=sData.data.alliData.alliance
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance then
                            local aid=selfAlliance.aid
                            local uid=playerVoApi:getUid()
                          
                            allianceVoApi:apointRefreshData(2,aData)

                            if aData.level and aData.level_point then
                                allianceVoApi:setAllianceLevel(tonumber(aData.level))
                                allianceVoApi:setAllianceExp(tonumber(aData.level_point))

                                local params={uid,nil,nil,0,tonumber(aData.level),tonumber(aData.level_point),-1}
                                chatVoApi:sendUpdateMessage(9,params,aid+1)
                            end

                            if aData.skills then
                                for k,v in pairs(aData.skills) do
                                    if v and tonumber(v[1]) and tonumber(v[2]) then
                                        local skillId=tonumber(k) or tonumber(RemoveFirstChar(k))
                                        allianceSkillVoApi:setSkillLevel(skillId,tonumber(v[1]))
                                        allianceSkillVoApi:setSkillExp(skillId,tonumber(v[2]))
                                      
                                        local params={uid,nil,nil,skillId,tonumber(v[1]),tonumber(v[2]),-1}
                                        chatVoApi:sendUpdateMessage(9,params,aid+1)
                                    end
                                end
                            end
                        end
                    end
                end

                --初始化战报数据
                if sData.data.report then
                    if sData.data.report.w and sData.data.report.w==1 then
                        if isAddAexp==true then
                            local selfAlliance=allianceVoApi:getSelfAlliance()
                            local rewards,addexp=allianceFubenVoApi:getBossFubenRewards()
                            local curExp=tonumber(selfAlliance.exp)+tonumber(addexp)
                            allianceVoApi:setAllianceExp(curExp) --添加军团经验
                        end
                        sData.data.report.star=3 --前台写死的胜利星级
                    end
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceBossBattleScene"
                    local attackData={data=sData.data,isAttacker=true,isReport=false,destoryPaotou=destoryPaotou}
                    allianceBossBattleScene:initData(attackData)
                    --添加副本boss进攻奖励
                    if sData.data.report.r then
                        local awardTab=FormatItem(sData.data.report.r)
                        if awardTab and SizeOfTable(awardTab)>0 then
                            for k,v in pairs(awardTab) do
                                G_addPlayerAward(v.type,v.key,v.id,v.num,isAddAexp)
                            end
                        end
                    end       
                end
                allianceFubenVoApi:setAttackCount()
                if chapterTaskVoApi then
                    chapterTaskVoApi:addTaskProgressByType("jq15",1)
                end
                self:close()
            end
        end
        local function ecBattleCallback(fn,data)
            local cresult,retTb=base:checkServerData(data)
            if cresult==true then
                retTb.isFuben=true
                battleScene:initData(retTb)

                local usedResetNum=accessoryVoApi:getUsedResetNum()
                if usedResetNum==0 then
                    playerVoApi:setValue("energy",playerVoApi:getEnergy()-1)
                end

                local updateData={}
                if retTb.data and retTb.data.report then
                    if retTb.data.report.star then
                        local star=tonumber(retTb.data.report.star)
                        if star>0 then
                            accessoryVoApi:attackUpdate(self.ecId,star)
                        end
                    end
                    if retTb.data.report.r then
                        local awardTab=FormatItem(retTb.data.report.r)
                        if awardTab and SizeOfTable(awardTab)>0 then
                            for k,v in pairs(awardTab) do
                                G_addPlayerAward(v.type,v.key,v.id,v.num)
                            end
                        end
                    end
                    if retTb.data.report.w and retTb.data.report.w == 1 and chapterTaskVoApi then
                        chapterTaskVoApi:addTaskProgressByType("jq16",1)
                    end
                end

                --添加配件和碎片、原材料
                if retTb.data and retTb.data.echallengebattle and retTb.data.echallengebattle.reward then
                    local accessory=retTb.data.echallengebattle.reward
                    accessoryVoApi:addNewData(accessory)
                end
                
                accessoryVoApi:setFlag(0)
                self:close(false)
            end
        end
        
        local function equipBattleCallback(fn,data)
            local cresult,sData=base:checkServerData(data)
            if cresult==true then
                
                
                -- local usedResetNum=heroEquipChallengeVoApi:getUseEnergyNum()
                -- if usedResetNum==0 then
                --     playerVoApi:setValue("energy",playerVoApi:getEnergy()-1)
                -- end
                if sData and sData.data and sData.data.hchallenge then
                    heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                end
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                end
                if sData.data and sData.data.report then
                    sData.ecId=self.equipSid
                    battleScene:initData(sData,nil,self.callBack)
                end
                self:close(false)
            end
            heroEquipChallengeVoApi:setIfNeedSendECRequest(true)
        end
        -- 如果是精英关卡，则判断是否还有攻击次数
        if self.eliteStoryId~=nil then
            local canBattleNum = elitePointVoApi:getEliteBattleNum()
            -- 已经购买的次数
            local hasBuyNum = elitePointVoApi:getEliteResetNum()
            -- 可购买的次数
            local canBuyNum = elitePointCfg.commonCfg.resetNum[playerVoApi:getVipLevel()+1]
            -- 剩余购买次数
            local buyCount = canBuyNum-hasBuyNum
            if canBattleNum<=0 then
                if buyCount>0 then
                    local function buyEliteFunc()
                        local function buyEliteBattleCallBack(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                if sData.data and sData.data.schallenge and sData.data.schallenge.pernum then
                                    elitePointVoApi:setEliteBattleNum(sData.data.schallenge.pernum)
                                end
                                if sData.data and sData.data.schallenge and sData.data.schallenge.resetnum then
                                    elitePointVoApi:setEliteResetNum(sData.data.schallenge.resetnum)
                                end
                                if sData.data and sData.data.schallenge and sData.data.schallenge.reset_at then
                                    elitePointVoApi:setEliteResetTime(sData.data.schallenge.reset_at)
                                end
                            end
                        end
                        -- 第二参数action为1时购买，不传则是同步数据
                        socketHelper:schallengeBuyElite(playerVoApi:getUid(),1,buyEliteBattleCallBack)
                    end
                    -- 购买需要的钻石
                    local resetGem = elitePointVoApi:getNeedGemForBuy()
                    -- 购买的攻击次数
                    local perNum = 0
                    if elitePointCfg and elitePointCfg.commonCfg then
                        perNum = elitePointCfg.commonCfg.pernum
                    end
                    local function buyFunc()
                        -- 判断钻石是否足够
                        local needGem = resetGem - playerVoApi:getGems()
                        if needGem>0 then
                            GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,resetGem)
                        else
                            buyEliteFunc()
                        end
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyFunc,getlocal("dialog_title_prompt"),getlocal("elite_can_buy_prompt",{resetGem,perNum}),nil,self.layerNum+1)
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("elite_can_not_buy"),nil,self.layerNum+1)
                end
                do return end 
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
                --G_addFlickerByTimes(self.addBtn,4.2,4.2,getCenterPoint(self.addBtn),3)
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

             local t1={}
             local hTb=nil
             -- local equipId = superEquipVoApi:getBattleEquip(3)
             local equipId = superEquipVoApi:getTmpEquip()
             local planePos=planeVoApi:getTmpEquip()
             if heroVoApi:isHaveTroops() then
                hTb = heroVoApi:getMachiningHeroList(retTb)
             end
             local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            
            local function sendFightRequest()

                if self.ecId and self.ecId>0 then
                    t1={defender="s"..self.ecId,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    socketHelper:echallengeBattle(t1,ecBattleCallback)

                    if G_getCache("hcgc_task_guid11")=="true" then
                        hcgcGuide:toNextStep(11, 7, "hcgc_task_guid11")
                    end
                elseif self.fubenId and self.fubenId>0 then
                    t1={defender=self.fubenId,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    if self.usePropTab and SizeOfTable(self.usePropTab)>0 then
                        t1.use=self.usePropTab
                    end
                    socketHelper:achallengeBattle(t1,achallengeBattleCallback)
                elseif self.params.allianceFubenRaid == true then -- 军团副本扫荡
                    local function raidCallBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            if sData.data.reward then
                                FormatItem2(sData.data.reward,true,true)
                            end
                            if self.callFun then
                                self.callFun(true)
                            end
                            self:close()
                        end
                    end
                    local equipId=superEquipVoApi:getTmpEquip()
                    t1={defender=1,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    socketHelper:achallengeBattleRaid(t1,raidCallBack)
                elseif self.isBossFu==true then
                    local equipId=superEquipVoApi:getTmpEquip()
                    t1={defender=1,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    socketHelper:allianceBossAttack(t1,allianceBossBattleCallback)
                elseif self.equipSid and self.equipSid>0 then
                    t1={sid=self.equipSid,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    socketHelper:equipbattle(t1,equipBattleCallback)
                else
                    t1={defender=stid,fleetinfo=retTb,hero=hTb,equip=equipId,plane=planePos,sequipSkill=redEquipVoApi:getTmpEquipSkill(), at=aiTb}
                    t1=GF_reqAddTroops(t1, G_FIGHT_TYPE_GQ)
                    if newGuidMgr:isNewGuiding()==true then
                        t1.isTutorial=1
                        if newGuidMgr.waitSkip ~= nil then
                            do
                              return
                            end
                        end
                    end
                    --local t1={fleetinfo={{10022,3},{10023,3},{10021,3},{10025,3},{10015,2},{10024,1}}}
                    --local t1={fleetinfo={{10004,5},{10005,5},{10011,3},{10001,5},{10002,5},{10003,5}}}
                    --local t1={fleetinfo={{10031,10},{10032,10},{10034,25},{10001,18},{10035,5},{10033,15}}}
                    --local t1={fleetinfo={{},{},{},{10022,20},{10022,20},{}}}
                    G_showLoginLoading()
                    if self.eliteStoryId==nil then
                        base:setCurChallengeId(stid)
                        socketHelper:startBattleForNPC(t1,serverResponse) -- 普通关卡
                    else
                        socketHelper:startBattleForElite(t1,serverResponse) -- 精英关卡
                    end
                 end
            end
            --双方战力比较
            local myFight = 0--我方派兵战力
            local enemyFight = 0--敌方派兵战力
            -- if base.youhuaSwitch == 1 and newGuidMgr:isNewGuiding() == false then
            if false then
                myFight = tankVoApi:getFightingByTanksAndHero(retTb,hTb,equipId)

                if self.ecId and self.ecId>0 then--补给线
                elseif self.fubenId and self.fubenId>0 then--军团副本
                elseif self.equipSid and self.equipSid>0 then
                    local equipOpenLv=base.heroEquipOpenLv or 30
                    if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv and heroEquipChallengeVoApi then
                        local maxStarNum= heroEquipChallengeVoApi:getPointMaxStarNum()
                        local chapterId,pointId=heroEquipChallengeVoApi:getChapterIdByPointId(self.equipSid)
                        local starNumber = heroEquipChallengeVoApi:getPointCurStarNum(chapterId,pointId)
                        if starNumber and starNumber < maxStarNum and hChallengeCfg then--三星关卡不再提示
                            enemyFight = tonumber(hChallengeCfg.list[self.equipSid].power)
                        end
                    end
                else
                    local maxStarNum = 3
                    local starNumber,checkPointData

                    if self.eliteStoryId==nil and self.storyId then--关卡
                        if checkPointVoApi then
                            local cfg = checkPointVoApi:getCfgBySid(self.storyId)
                            if cfg then
                                checkPointData = checkPointVoApi:getUnlockChapter(cfg.chapter,tonumber(cfg.index)+1)
                                if checkPointData then
                                    starNumber = checkPointData.starNum
                                end
                                if starNumber and starNumber < maxStarNum and cfg.power then
                                    enemyFight = tonumber(cfg.power)
                                end
                            end
                        end
                    else--剧情战役
                        if elitePointVoApi and base.ifAccessoryOpen==1 then
                            local cfg = elitePointVoApi:getCfgBySid(self.eliteStoryId)
                            if cfg then
                                checkPointData = elitePointVoApi:getUnlockChapter(cfg.chapter,tonumber(cfg.index)+1)
                                if checkPointData then
                                    starNumber = checkPointData.starNum
                                end
                                if starNumber and starNumber < maxStarNum and cfg.power then
                                    if base.armor == 1 then
                                        enemyFight = cfg.power[2]
                                    else
                                        enemyFight = cfg.power[1]
                                    end
                                end
                            end                            
                        end
                    end
                end
            end

            if enemyFight == nil then
                enemyFight = 0
            end

            

            if enemyFight > 0 and myFight < enemyFight and (myFight/enemyFight) < 0.4 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sendFightRequest,getlocal("dialog_title_prompt"),getlocal("youhua_fightToLowTip"),nil,self.layerNum+1)
            else
                sendFightRequest()
            end
        end
    
    end
    
    local btnStr = getlocal("attackGo")
    if self.params.allianceFubenRaid == true then
        btnStr = getlocal("elite_challenge_raid_btn")
    end
    local fightItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,touchFight,nil,btnStr,G_troopsFSize)
    local fightMenu=CCMenu:createWithItem(fightItem);
    if needShowRaid == true then
        fightItem:setScale(0.85)
        fightMenu:setPosition(ccp(540,G_troopsBtnY))
    else
        fightMenu:setPosition(ccp(520,G_troopsBtnY))
    end

    fightMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.myLayerTab1:addChild(fightMenu)

    -- if (self.storyId and ((base.raid==1 and self.eliteStoryId==nil) or (base.elitePointRaid==1 and self.eliteStoryId~=nil))) or self.equipSid then
    if needShowRaid == true then
        -- 扫荡功能
        local maxStarNum
        local starNumber=0

        local cfg
        local checkPointData
        
        --装备探索相关
        local chapterId--章节
        local pointId--第几关
        
        if self.equipSid then
            maxStarNum= heroEquipChallengeVoApi:getPointMaxStarNum()
            chapterId,pointId=heroEquipChallengeVoApi:getChapterIdByPointId(self.equipSid)
            print("~~~~~~~装备探索：", chapterId, pointId)
            starNumber = heroEquipChallengeVoApi:getPointCurStarNum(chapterId,pointId)
            
        else
            maxStarNum = 3
            if self.eliteStoryId==nil then
                cfg = checkPointVoApi:getCfgBySid(self.storyId)
                checkPointData = checkPointVoApi:getUnlockChapter(cfg.chapter,tonumber(cfg.index)+1)
            else
                cfg = elitePointVoApi:getCfgBySid(self.storyId)
                checkPointData = elitePointVoApi:getUnlockChapter(cfg.chapter,tonumber(cfg.index)+1)
            end
            if checkPointData and checkPointData.starNum then
                starNumber = checkPointData.starNum
            end
        end

        local sDLayerNum = self.layerNum+1
        local function startRaid(times,repairType,isElite,heroEquipExploreId)
            local function serverResponse(fn,data)
                G_cancleLoginLoading()
                local cresult,sData=base:checkServerData(data)
                if cresult==true and sData.data and sData.data.reports then     
                    local title=getlocal("elite_challenge_raid_btn")
                    local content={}
                    local lbColor={}

                    local repair = sData.data.repair

                     --response.data.overflag=0 正常完成  -1能量不够 -2兵力不够
                    local endFlag = sData.data.overflag

                    local rewardTab = sData.data.reports

                    if sData and sData.data and sData.data.hchallenge then
                        heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                    end
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end
                    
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
                                    for k1,v1 in pairs(awardTab) do
                                        local addBag = false
                                        -- 海兵经验需要特殊处理
                                        if v1.type=="am" and v1.key=="exp" then
                                            addBag = true
                                        elseif v1.type == "f" then
                                            addBag = true
                                        end
                                        if addBag == true then
                                            G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                                        end
                                    end

                                    if v.acaward and type(v.acaward)=="table" then
                                        for kk,vv in pairs(v.acaward) do
                                            local typeAndKey = Split(kk,"_")
                                            if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                                                local mKey = typeAndKey[2]
                                                if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
                                                    local acDragonBFVo = activityVoApi:getActivityVo("zongzizuozhan")
                                                    if acDragonBFVo ~= nil and activityVoApi:isStart(acDragonBFVo) == true then
                                                        table.insert(awardTab,{name=getlocal("activity_dragonBF_"..mKey),num=tonumber(vv),pic="acDragonBF_"..mKey..".png",desc="activity_dragonBF_"..mKey,type="zongzizuozhan",index=SizeOfTable(awardTab)+1})
                                                    end
                                                end
                                            elseif acAutumnCarnivalVoApi then
                                                local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                                                if cfg then
                                                    local acCfg = cfg[kk]
                                                    if acCfg then
                                                        table.insert(awardTab,{name=getlocal(acCfg.name),num=vv,pic=acCfg.icon,desc=acCfg.des,id=nil,type=nil,index=SizeOfTable(awardTab)+1,key=nil,eType=nil,equipId=nil})
                                                    end
                                                end
                                            end
                                        end
                                    end

                                    if v.acaward and v.acaward.egg2 then
                                        table.insert(awardTab,{name=getlocal("activity_searchEasterEgg_egg2"),num=v.acaward.egg2,pic="searchEasterEgg2.png",desc=getlocal("activity_searchEasterEgg_egg2"),type="egg",index=SizeOfTable(awardTab)+1})
                                    end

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
                    if endFlag==-3 then
                        endRaidStr=getlocal("elite_raid_no_battle_count")
                        table.insert(lbColor,G_ColorRed)
                    elseif endFlag==-2 then
                        endRaidStr=getlocal("challenge_raid_noBoat")
                        table.insert(lbColor,G_ColorRed)
                    elseif endFlag==-1 then
                        endRaidStr=getlocal("challenge_raid_noEnergy")
                        table.insert(lbColor,G_ColorRed)
                    else
                        endRaidStr=getlocal("challenge_raid_complete")
                        table.insert(lbColor,G_ColorWhite)
                        nextNum = times
                    end
                    table.insert(content,endRaidStr)

                    smallDialog:showECRaidDialog(title,content,true,sDLayerNum,lbColor,startRaid,true,{type = 1,num = nextNum,repairType = repairType,isElite = isElite,heroEquipExploreId = heroEquipExploreId})
                    if self then
                        if self.callBack then
                            self.callBack()
                        end
                        if self.callFun then
                            self.callFun()
                        end
                        self:close(false)
                    end
                end
            end

            local t1={defender=stid, num=times}
            G_showLoginLoading()
            if heroEquipExploreId then
                --cmd: hchallenge.multiplebattle  
                --params: action 次数  sid 关卡id  repair 修复类型 equip 超级装备id hero将领 fleetinfo舰队信息
                t1={sid=heroEquipExploreId, num=times}                    
                socketHelper:equipMultiplebattle(t1,serverResponse)
            elseif isElite==nil then
                socketHelper:challageRaid(t1,serverResponse)
            else
                socketHelper:schallageRaid(t1,serverResponse)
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

            local vip = playerVoApi:getVipLevel()
            if playerVoApi:getVipLevel()<3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("challenge_raid_VipLimit",{3}),30)
                do 
                    return 
                end
            end

            local isEneryEnought = true
            local currentEnery = playerVoApi:getEnergy()
            if currentEnery == 0 then
                isEneryEnought = false
            elseif self.equipSid then
                local needEnergy = 2
                if hChallengeCfg and hChallengeCfg.useEnergy then
                    needEnergy = hChallengeCfg.useEnergy
                end
                if math.floor(currentEnery/needEnergy) == 0 then
                    isEneryEnought = false
                end
            elseif self.eliteStoryId then
                local needEnergy = 2
                if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.consumeEnergy then
                    needEnergy = elitePointCfg.commonCfg.consumeEnergy
                end
                if math.floor(currentEnery/needEnergy) == 0 then
                    isEneryEnought = false
                end
            end

            if isEneryEnought == false then
                local function buyEnergy()
                    G_buyEnergy(self.layerNum+1)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
                do
                    return
                end
            end
 
            local tab=tankVoApi:getTanksTbByType(3)

            local isEableAttack=true
            local num=0
            for k,v in pairs(tab) do
                if SizeOfTable(v)==0 then
                    num=num+1
                end
            end
            if num==6 then
                isEableAttack=false
            end

            if self.eliteStoryId and elitePointVoApi and elitePointVoApi:getEliteBattleNum() == 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage7006"),30)
                do
                    return
                end
            end

            local function closeRaid()
                self.oneClicked = nil
            end
            self.oneClicked = true
            if self.equipSid then
                local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(chapterId,pointId)
                if curNum > 0 then
                    smallDialog:showChallageRaidDialog(chapterId,pointId,self.layerNum+1,startRaid,closeRaid,nil,self.equipSid)
                end
            else
                smallDialog:showChallageRaidDialog(cfg.chapter,tonumber(cfg.index)+1,self.layerNum+1,startRaid,closeRaid,self.eliteStoryId)
            end
        end
        local raidItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,touchRaid,nil,getlocal("elite_challenge_raid_btn"),G_troopsFSize)
        local raidMenu=CCMenu:createWithItem(raidItem)
        raidItem:setScale(0.85)
        raidMenu:setPosition(ccp(247,G_troopsBtnY))
        raidMenu:setTouchPriority((-(self.layerNum-1)*20-7))
        self.myLayerTab1:addChild(raidMenu)

        if newGuidMgr:isNewGuiding()==true or starNumber < maxStarNum then
            raidItem:setEnabled(false)
        end
    end
    

    if self.fubenId==nil and self.ecId==nil and (self.storyId or self.eliteStoryId or self.equipSid) then
        local function showInfo()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            if self.equipSid  then
                local detailData=heroEquipChallengeVoApi:getChapterDetail(self.equipSid)
                if detailData==nil then
                    local function challengeInfoHandler(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.hchallengeInfo then
                                heroEquipChallengeVoApi:formatChapterDetail(self.equipSid,sData.data.hchallengeInfo)
                                smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),nil,nil,self.equipSid)
                            end
                        end
                    end
                    socketHelper:echallengeInfo(self.equipSid,challengeInfoHandler)
                else
                    smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),nil,nil,self.equipSid)
                end
            elseif self.eliteStoryId==nil then-- 普通关卡
                -- local detailData=checkPointVoApi:getChapterDetail(self.storyId)
                -- if detailData==nil then
                    -- 每次打开普通关卡详情都要请求数据，因为经验值会有buff影响，需要从后端重新获取
                    local function challengeInfoHandler(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.challengeInfo then
                                checkPointVoApi:formatChapterDetail(self.storyId,sData.data.challengeInfo)
                                smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),self.storyId)
                            end
                        end
                    end
                    local cid=tonumber(self.storyId)-10000
                    socketHelper:challengeInfo(cid,challengeInfoHandler)
                -- else
                --     smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),self.storyId)
                -- end
            else
                -- 精英关卡 (剧情战役)
                local detailData=elitePointVoApi:getChapterDetail(self.eliteStoryId)
                if detailData==nil then
                    local function challengeInfoHandler(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.schallengeInfo then
                                elitePointVoApi:formatChapterDetail(self.eliteStoryId,sData.data.schallengeInfo)
                                local isElite = true -- 精英关卡显示标记
                                smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),self.eliteStoryId,isElite) 
                            end
                        end
                    end
                    local cid=tonumber(self.eliteStoryId)-10000
                    socketHelper:schallengeInfo(cid,challengeInfoHandler)
                else
                    local isElite = true -- 精英关卡显示标记
                    smallDialog:showCheckPointDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("check_point_detail"),self.eliteStoryId,isElite)
                end
            end
        end

        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
        infoItem:setScale(0.8)
        infoItem:setAnchorPoint(ccp(0.5,0.5))
        local infoBtn = CCMenu:createWithItem(infoItem)
        -- infoBtn:setPosition(ccp(100,tHeight-530))
        infoBtn:setPosition(ccp(80,G_textY+20))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.myLayerTab1:addChild(infoBtn,3)
    end
    
    -- if self.storyId or self.fubenId or self.ecId then
        local tType=3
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
            smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,tType,self.isShowTank,self.myLayerTab1)
        end
        local formationItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,formationHandler,nil,getlocal("formation"),G_troopsFSize)
        local formationMenu=CCMenu:createWithItem(formationItem)
        if needShowRaid == true then
            formationMenu:setPosition(ccp(100,G_troopsBtnY))
            formationItem:setScale(0.85)
        else
            formationMenu:setPosition(ccp(120,G_troopsBtnY))
        end
        formationMenu:setTouchPriority((-(self.layerNum-1)*20-6))
        self.myLayerTab1:addChild(formationMenu)
    -- end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankStoryDialog:eventHandler(handler,fn,idx,cel)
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
function tankStoryDialog:tabClick(idx)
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
            local tankTb = tankVoApi:getTanksTbByType(3)
            local heroTb = heroVoApi:getHeroTroopsByType(3)
            local equip = superEquipVoApi:getTmpEquip()
            local planePos = planeVoApi:getTmpEquip()
            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            G_updateSelectTankLayer(3,self.myLayerTab1,self.layerNum,self.isShowTank,tankTb,heroTb,equip,planePos,aiTb)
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
--    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function tankStoryDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function tankStoryDialog:cellClick(idx)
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

function tankStoryDialog:refreshTab3()
    self.repairTank=tankVoApi:getRepairTanks()
    self.myLayerTab3:removeFromParentAndCleanup(true)
    self:initTab3Layer()
    self.myLayerTab3:setVisible(true)
    self.myLayerTab3:setPosition(ccp(0,0))
    self.tv:reloadData()

end
function tankStoryDialog:tick()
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
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(3)}))
            end
            -- 繁荣度提升带兵量
            local boomTroopsNumLb = tolua.cast(self.myLayerTab1:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
            -- 检测带兵量是否变化
            G_checkTroopsChanged(3,self.myLayerTab1,self.layerNum+1)
        end
    end
end


function tankStoryDialog:clearVar()
    if self and self.tv then
        self.tv:reloadData()
    end
end

function tankStoryDialog:dispose()

    if self.callFun then
        self.callFun()
    end
    superEquipVoApi:setBattleEquip(3,superEquipVoApi:getTmpEquip())
    planeVoApi:setBattleEquip(3,planeVoApi:getTmpEquip())

    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    AITroopsFleetVoApi:setAITroopsByType(3, aiTb)

    GF_saveTemTroops(3)

    self.isShowTank=1
    G_AllianceDialogTb["tankStoryDialog"]=nil
    heroVoApi:clearTroops()

    self.fubenId=nil
    self.propTab=nil
    --tankVoApi:clearTanksTbByType(3)

    self.oneClicked=nil

    self.eliteStoryId = nil

    self.equipSid = nil
    self.callBack = nil

    
    self.playerTab2:dispose()
    self.playerTab3:dispose()

    self.isBossFu = false

    self=nil
end

function tankStoryDialog:againAssignmentTab()


end




