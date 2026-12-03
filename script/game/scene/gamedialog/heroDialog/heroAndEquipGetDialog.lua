
-- 将领装备招募

heroAndEquipGetDialog ={}


heroAndEquipGetDialog=commonDialog:new()

function heroAndEquipGetDialog:new(successCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.initTime = base.serverTime
    nc.successCallBack=successCallBack

    G_ap("public/armyUniform/armyUniformImage3")
    G_ap("public/hero/heroBigTexture")
    return nc
end

function heroAndEquipGetDialog:dispose()

    base:removeFromNeedRefresh(self)

    -- G_displayAllCommonDialog()

    self.bgLayer = nil
    self = nil

    G_rp("public/armyUniform/armyUniformImage3")
    G_rp("public/hero/heroBigTexture")
end

function heroAndEquipGetDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function heroAndEquipGetDialog:initTableView()
    -- if self.panel and not tolua.isnull(self.panel) then
    --     self.panel:removeFromParentAndCleanup(true)
    -- end
    -- self.panel = CCNode:create()
    -- self.panel:setAnchorPoint(ccp(0, 0))
    -- self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    -- self.panel:setPosition(0, 0)
    -- self.bgLayer:addChild(self.panel)

    self:initHeroGet()
    if playerVoApi:getPlayerLevel()>(base.heroEquipOpenLv or 30) then
        self:initEquipGet()
    end
    self:tick()
end

function heroAndEquipGetDialog:heroOneLottery(callback)
    if playerVoApi:getGems()<heroCfg.payTicketCost then 
        GemsNotEnoughDialog(nil,nil,heroCfg.payTicketCost-playerVoApi:getGems(),self.layerNum+1,heroCfg.payTicketCost)
        do
            return
        end
    end
    
    local function onConfirm()
        socketHelper:heroLottery(2,nil,callback)
    end
    local str = getlocal("eliteRecruitCostGold",{heroCfg.payTicketCost})
    if base.harmonyversion == 1 then
        local systemCfg = G_getShenHeAward("hero",true)
        local getPropItem = FormatItem(systemCfg)[1]
        str = getlocal("harmony_eliteRecruitCostGold",{heroCfg.payTicketCost,1,getPropItem.name})
    end
    
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
end

function heroAndEquipGetDialog:heroTenLottery(callback)
    if playerVoApi:getGems()<heroCfg.payTicketTenCost then 
        GemsNotEnoughDialog(nil,nil,heroCfg.payTicketTenCost-playerVoApi:getGems(),self.layerNum+1,heroCfg.payTicketTenCost)
        do
            return
        end
    end
    local function onConfirm()
        socketHelper:heroTenlottery(callback)
    end
    local str = getlocal("eliteRecruitCostGold",{heroCfg.payTicketTenCost})
    if base.harmonyversion == 1 then
        local systemCfg = G_getShenHeAward("hero",true)
        local getPropItem = FormatItem(systemCfg)[1]
        str = getlocal("harmony_eliteRecruitCostGold",{heroCfg.payTicketTenCost,10,getPropItem.name})
    elseif G_getBHVersion()==2 then
        str = getlocal("neweliteRecruitCostGold",{heroCfg.payTicketTenCost})
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
end

function heroAndEquipGetDialog:initHeroGet()
    local bkgSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-150), "hero_get_hero_bkg.png", {anchorCcp=ccp(0.5,1)})

    if G_getCurChoseLanguage()=="cn" then
        G_addSp(bkgSp, ccp(G_SW-50, G_getH(bkgSp)-28-56), "hero_get_hero_lb.png", {anchorCcp=ccp(1,0)})
    else
        G_addLb(bkgSp, ccp(G_SW-50, G_getH(bkgSp)-28-56), getlocal("newUI_hero_get_desc"), 35, {anchorCcp=ccp(1,0), boldFlag=true, fColor=ccc3(249,246,216)})
    end


    local params = {}
    params.btnPic = "adj_icon_probability.png"
    params.btnScale = 1
    params.descStr=""
    params.descFontSize = G_getLS(22,16)

    G_addHistoryBtn(1,bkgSp,self.layerNum,G_SW-50,150,"adj_icon_record.png","")
    G_addRateBtn(bkgSp,"xrzm",self.layerNum,G_SW-180,150,params)

    local oneCost=heroCfg.payTicketCost
    local tenCost=heroCfg.payTicketTenCost

    -- G_addSp(bkgSp, ccp(G_SW-50, G_getH(bkgSx)-35), "IconGold.png", {anchorCcp=ccp(1,1)})

    local function recruitHandler(a,b,idx)
        if idx==1 then
            local function callback(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local oldIsFree=heroVoApi:isFreeAdvancedLottery()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    
                    --bagVoApi:addBag(447,1)
                    if oldIsFree~=0 then
                        playerVoApi:setGems(playerVoApi:getGems()-heroCfg.payTicketCost)
                    end
                    self:tick()
                    if sData.data.reward then
                        local addItemForHarmony
                        if base.harmonyversion == 1 and sData.data.hReward then
                            local haward = sData.data.hReward
                            if haward and haward[1] then
                                local hawardf = FormatItem(haward[1])[1]
                                G_addPlayerAward(hawardf.type,hawardf.key,hawardf.id,hawardf.num,false,true)
                                addItemForHarmony = getlocal("sh_activity_equipSearch_buy_award",{hawardf.name,hawardf.num})
                            end
                            local rewardTb = FormatItem(sData.data.reward,nil,true)
                            local function lotteryHandler()
                                self:heroOneLottery(callback)
                            end
                            local rewardTb = FormatItem(sData.data.reward,nil,true)
                            G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,rewardTb,{shenHeTip=addItemForHarmony,btnInfo={func=lotteryHandler,str=getlocal("adjutant_get_btnLb",{1}),costNum=heroCfg.payTicketCost}})
                            -- self:showHero(sData.data.reward,oldHeroList,addItemForHarmony)
                        else
                            -- self:showHero(sData.data.reward,oldHeroList) 
                            local rewardTb = FormatItem(sData.data.reward,nil,true)
                            local function lotteryHandler()
                                self:heroOneLottery(callback)
                            end
                            G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,rewardTb,{btnInfo={func=lotteryHandler,str=getlocal("adjutant_get_btnLb",{1}),costNum=heroCfg.payTicketCost}})
                        end
                    end
                    if base.playIntegrateSwitch == 1 then
                        eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                    end
                    
                end
            end
            local function addheroCallback(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    
                    heroVoApi:setHeroGuide(2,1)
                    self:tick()
                    local reward={h={}}
                    reward.h[heroCfg.right[1]]=heroCfg.right[2]
                    -- self:showHero(reward,oldHeroList) 
                    local rewardTb = FormatItem(reward,nil,true)
                    G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,rewardTb) 
                end
            end
            if heroVoApi:getHeroGuide(2)==0 then
                socketHelper:heroAddhero(2,addheroCallback)
            else
                if heroVoApi:isFreeAdvancedLottery()==0 then
                    socketHelper:heroLottery(2,1,callback)
                else
                    self:heroOneLottery(callback)
                end
            end
        else
            if G_getBHVersion()==2 then
                local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                local coutNums2 =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
                if coutNums2~=nil and coutNums2 >=10 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("upperTen"),nil,self.layerNum+1)
                    do return end
                end 
            end
            local function callback3(fn,data)
                local oldHeroList3=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    playerVoApi:setGems(playerVoApi:getGems()-heroCfg.payTicketTenCost)
                    if G_getBHVersion()==2 then
                        bagVoApi:addBag(448,2)
                    end
                    self:tick()

                    if sData.data.hero and sData.data.hero.report and self and self.bgLayer then
                        local content={}
                        local msgContent={}
                        local report=sData.data.hero.report or {}
                        local addShowStr
                        if base.harmonyversion == 1 then
                            local haward = sData.data.hReward
                            if haward and haward[1] then
                                local hitem = FormatItem(haward[1])[1]
                                addShowStr=getlocal("sh_activity_equipSearch_buy_award",{hitem.name,hitem.num})
                                G_addPlayerAward(hitem.type,hitem.key,hitem.id,hitem.num,nil,true)
                            end                                    
                        end
                        for k,v in pairs(report) do
                            local awardTb=FormatItem(v[1]) or {}
                            local award=awardTb[1]

                            local showStr=""
                            local existStr=""
                            if award.type=="h" and award.eType=="h" then
                                local type,heroIsExist,addNum=heroVoApi:getNewHeroData(award,oldHeroList3)
                                if heroIsExist==true then
                                    if heroVoApi:heroHonorIsOpen()==true and heroVoApi:getIsHonored(award.key)==true then
                                        existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                                        if addNum and addNum>0 then
                                            local pid=heroCfg.getSkillItem
                                            local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                            bagVoApi:addBag(id,addNum)
                                        end
                                    else
                                        if newProductOrder then
                                            existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                                        else
                                            existStr=","..getlocal("alreadyHasDesc",{addNum})
                                        end
                                    end
                                elseif heroIsExist==false then
                                    local vo = heroVo:new()
                                    vo.hid=award.key
                                    vo.level=1
                                    vo.points=0
                                    vo.productOrder=award.num
                                    vo.skill={}
                                    table.insert(oldHeroList3,vo)

                                    heroVoApi:getNewHeroChat(award.key)
                                end
                                showStr=getlocal("congratulationsGet",{award.name})..existStr

                                -- heroVoApi:getNewHeroChat(award.key)
                            else
                                showStr=getlocal("congratulationsGet",{award.name .. "x" .. award.num})
                                if award.type=="h" and award.eType=="s" then
                                    local heroid=heroCfg.soul2hero[award.key]
                                    if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(heroid)==true then
                                        existStr=","..getlocal("hero_honor_recruit_honored_hero",{award.num})
                                        showStr=showStr..existStr
                                        local addNum=award.num
                                        if addNum and addNum>0 then
                                            local pid=heroCfg.getSkillItem
                                            local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                            bagVoApi:addBag(id,addNum)
                                        end
                                    end
                                end
                            end
                            table.insert(msgContent,showStr)
                            -- table.insert(content,{award=award,point=0,index=k})
                            table.insert(content,award)

                            G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                        end

                        if content and SizeOfTable(content)>0 then
                            local function lotteryHandler()
                                self:heroTenLottery(callback3)
                            end
                            G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,content,{shenHeTip=addShowStr,btnInfo={func=lotteryHandler,str=getlocal("adjutant_get_btnLb",{10}),costNum=heroCfg.payTicketTenCost}})
                            -- local function confirmHandler(awardIdx)
                            -- end
                            -- local titleStr = getlocal("heroRecruitTotal")
                            -- if G_getBHVersion()==2 then
                            --     titleStr = getlocal("award")
                            -- end
                            -- smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),titleStr,content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,msgContent,nil,nil,nil,nil,nil,nil,addShowStr)
                        end
                    end

                    if G_getBHVersion()==2 then
                        local dataKeys="hero_2TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                        local timeNow2 =base.serverTime
                        CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow2))
                        CCUserDefault:sharedUserDefault():flush()

                        local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                        local coutNums2 =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
                        if coutNums2~=nil and coutNums2 <10 then
                            coutNums2 =coutNums2+1
                        end
                        if coutNums2==nil then
                            coutNums2=0
                        end
                        if self.tenCountsLb2 then
                            self.tenCountsLb2:setString(getlocal("dailyTenCounts",{coutNums2}))
                        end
                        CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums2))
                        CCUserDefault:sharedUserDefault():flush()  
                    end

                end
            end

            self:heroTenLottery(callback3)
        end
    end

    local bx=G_getLS(80,50)
    local sy=80
    local btn=G_addSp(bkgSp, ccp(G_SW*0.25,sy-38), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=recruitHandler, tag=1})
    self.oneHeroBtn=btn
    self.oneGemSp=G_addSp(btn, ccp(bx, G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    self.oneGemLb=G_addLb(btn, ccp(bx, G_getH(btn)*0.5), heroCfg.payTicketCost, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(btn, ccp(bx+50, G_getH(btn)*0.5), getlocal("adjutant_get_btnLb",{1}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    self.heroCdLb=G_addWrapLb(bkgSp, ccp(G_SW*0.25, sy+15), "", G_getLS(20,16), G_getW(btn), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.heroFreeLb=G_addLb(btn, ccp(bx, G_getH(btn)*0.5), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local btn=G_addSp(bkgSp, ccp(G_SW*0.75,sy-38), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=recruitHandler, tag=2})
    G_addSp(btn, ccp(bx, G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    G_addLb(btn, ccp(bx, G_getH(btn)*0.5), heroCfg.payTicketTenCost, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(btn, ccp(bx+50, G_getH(btn)*0.5), getlocal("adjutant_get_btnLb",{10}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(btn, ccp(G_getPx(btn), G_getH(btn)+20), getlocal("newUI_hero_get_tips"), G_getLS(22,16), G_getW(btn), {anchorCcp=ccp(0,0.5), lbType="center"})
end

function heroAndEquipGetDialog:equipLotteryHandler(isTen,callBack)
    local lotteryGold = isTen==true and heroEquipAwakeShopCfg.payTicketTenCost or heroEquipAwakeShopCfg.payTicketCost
    if playerVoApi:getGems()<lotteryGold then 
        GemsNotEnoughDialog(nil,nil,lotteryGold-playerVoApi:getGems(),self.layerNum+1,lotteryGold)
        do return end
    end
    local function onConfirm( ... )
        socketHelper:equipLottery(isTen==true and 3 or 2,nil,callBack)
    end
    local str = getlocal("harmony_equiplab_prompt",{lotteryGold,isTen==true and 10 or 1})
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
end

function heroAndEquipGetDialog:initEquipGet()
    local bkgSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-160-360), "hero_get_equip_bkg.png", {anchorCcp=ccp(0.5,1)})

    if G_getCurChoseLanguage()=="cn" then
        G_addSp(bkgSp, ccp(G_SW-50, G_getH(bkgSp)-28-56), "hero_get_equip_lb.png", {anchorCcp=ccp(1,0)})
    else
        G_addLb(bkgSp, ccp(G_SW-50, G_getH(bkgSp)-28-56), getlocal("newUI_equip_get_desc"), 35, {anchorCcp=ccp(1,0), boldFlag=true, fColor=ccc3(161,223,255)})
    end

    local params = {}
    params.btnPic = "adj_icon_probability.png"
    params.btnScale = 1
    params.descStr=""
    params.descFontSize = G_getLS(22,16)
    
    G_addHistoryBtn(6,bkgSp,self.layerNum,G_SW-50,150,"adj_icon_record.png","")
    G_addRateBtn(bkgSp,"jlzb",self.layerNum,G_SW-180,150,params)

    local equipOpenLv=base.heroEquipOpenLv or 30
    if playerVoApi:getPlayerLevel()<equipOpenLv then
        return
    end


    local lotteryGold = heroEquipAwakeShopCfg.payTicketCost
    local lotteryTenGold = heroEquipAwakeShopCfg.payTicketTenCost
    self.lotteryTenGold=lotteryTenGold

    local function studyHandler(a,b,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if tag==11 then
            local prop_pid = heroEquipAwakeShopCfg.payitem
            local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
            local pid = nil
            if bagVoApi:getItemNumId(id)>0 then
                pid=1
            end
            local flag = heroEquipVoApi:checkIfHasFreeLottery()
            local function lotteryHandler(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip and sData.data.equip.report then
                        local function lotteryFunc()
                            self:equipLotteryHandler(false,lotteryHandler)
                        end
                        local rewardTb = FormatItem(sData.data.equip.report[1][1],nil,true)
                        local shenHeTip = getlocal("harmony_equiplab_prompt2",{1})
                        local params = {shenHeTip=shenHeTip,btnInfo={func=lotteryFunc,str=getlocal("harmony_equiplab2",{1}),costNum=heroEquipAwakeShopCfg.payTicketCost}}
                        if pid~=nil then
                            params.btnInfo = nil
                        end
                        G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,rewardTb,params)
                    end
                    local getid = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                    
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end
       
                    if flag==true then
                        self.isToday=true
                    elseif pid==nil then
                        playerVoApi:setGems(playerVoApi:getGems() - lotteryGold)
                    else
                        bagVoApi:useItemNumId(id,1)

                    end
                    bagVoApi:addBag(getid,1)
                    if base.playIntegrateSwitch == 1 then
                        eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                    end
     
                    self:refreshVisible()
                    if self.successCallBack then
                        self.successCallBack()
                    end
                end
            end
            if flag==true then
                socketHelper:equipLottery(1,nil,lotteryHandler)
            else
                if pid==nil then
                    self:equipLotteryHandler(false,lotteryHandler)
                else
                    socketHelper:equipLottery(2,pid,lotteryHandler)
                end
            end
            
        elseif tag==12 then
            local function lotteryHandler(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip and sData.data.equip.report then
                        local reward = {}
                        for k,v in pairs(sData.data.equip.report) do
                            local item = FormatItem(v[1])
                            table.insert(reward,item[1])
                            G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num)
                        end
                        local function lotteryFunc()
                            self:equipLotteryHandler(true,lotteryHandler)
                        end
                        local shenHeTip = getlocal("harmony_equiplab_prompt2",{10})
                        local params = {shenHeTip=shenHeTip,btnInfo={func=lotteryFunc,str=getlocal("harmony_equiplab2",{10}),costNum=heroEquipAwakeShopCfg.payTicketTenCost}}
                        if pid~=nil then
                            params.btnInfo = nil
                        end
                        G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,reward,params)
                    end
                    local id = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                    bagVoApi:addBag(id,10)
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end

                    playerVoApi:setGems(playerVoApi:getGems() - lotteryTenGold)

                    self:refreshVisible()
                    if self.successCallBack then
                        self.successCallBack()
                    end
                end
            end
            self:equipLotteryHandler(true,lotteryHandler)
        end
    end

    local prop_pid = heroEquipAwakeShopCfg.payitem
    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
    local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)

    local bx=G_getLS(80,50)
    local sy=80
    local btn=G_addSp(bkgSp, ccp(G_SW*0.25,sy-38), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=studyHandler, tag=11})
    self.oneEquipBtn=btn
    self.onePropSp2=G_addSp(btn, ccp(bx, G_getH(btn)*0.5), "icon_equip_lab.png", {anchorCcp=ccp(1,0.5)})
    self.onePropLb2=G_addLb(btn, ccp(bx, G_getH(btn)*0.5), propStr, 22, {anchorCcp=ccp(0,0.5)})
    self.oneGemSp2=G_addSp(btn, ccp(bx, G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    self.oneGemLb2=G_addLb(btn, ccp(bx, G_getH(btn)*0.5), lotteryGold, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(btn, ccp(bx+50, G_getH(btn)*0.5), getlocal("harmony_equiplab2",{1}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    self.heroCdLb2=G_addWrapLb(bkgSp, ccp(G_SW*0.25, sy+15), "", G_getLS(20,16), G_getW(btn), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.heroFreeLb2=G_addLb(btn, ccp(bx, G_getH(btn)*0.5), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local btn=G_addSp(bkgSp, ccp(G_SW*0.75,sy-38), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=studyHandler, tag=12})
    G_addSp(btn, ccp(bx, G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    G_addLb(btn, ccp(bx, G_getH(btn)*0.5), lotteryTenGold, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(btn, ccp(bx+50, G_getH(btn)*0.5), getlocal("harmony_equiplab2",{10}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(btn, ccp(G_getPx(btn), G_getH(btn)+20), getlocal("newUI_heroEquip_get_tips"), G_getLS(22,16), G_getW(btn), {anchorCcp=ccp(0,0.5), lbType="center"})
end

function heroAndEquipGetDialog:tick()
    local isFree,timeStr=heroVoApi:isFreeAdvancedLottery()
    local isFree=isFree==0 or heroVoApi:getHeroGuide(2)==0

    self.heroCdLb:setString(timeStr and getlocal("get_prop_title3",{timeStr}) or "")
    self.heroFreeLb:setVisible(isFree==true)
    self.oneGemSp:setVisible(isFree~=true)
    self.oneGemLb:setVisible(isFree~=true)
    local btn2=tolua.cast(self.oneHeroBtn:getChildByTag(111),"CCSprite")
    if isFree then
        if btn2==nil then
            G_addSp(self.oneHeroBtn, ccp(0,0), "newUI_btn10.png", {anchorCcp=ccp(0,0), childNum=0, tag=111})
        else
            btn2:setVisible(true)
        end
    elseif isFree==false and btn2 then
        btn2:setVisible(false)
    end


    if playerVoApi:getPlayerLevel()>(base.heroEquipOpenLv or 30) then
        local prop_pid = heroEquipAwakeShopCfg.payitem
        local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
        local isFree,timeStr2 = heroEquipVoApi:checkIfHasFreeLottery()

        if self.onePropSp2 then
            self.onePropSp2:setVisible(false)
            self.onePropLb2:setVisible(false)
        end

        if self.oneGemSp2 then
            if heroEquipVoApi:checkIfHasFreeLottery()==true then
                self.oneGemSp2:setVisible(false)
                self.oneGemLb2:setVisible(false)
            elseif bagVoApi:getItemNumId(id)>0 then
                self.oneGemSp2:setVisible(false)
                self.oneGemLb2:setVisible(false)

                self.onePropSp2:setVisible(true)
                self.onePropLb2:setVisible(true)
                local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
                self.onePropLb2:setString(propStr)
            else
                self.oneGemSp2:setVisible(true)
                self.oneGemLb2:setVisible(true)
            end
        end

        if self.heroCdLb2 then
            self.heroCdLb2:setString(timeStr2~=0 and getlocal("get_prop_title3",{timeStr2}) or "")
            self.heroFreeLb2:setVisible(isFree==true)
            local btn3=tolua.cast(self.oneEquipBtn:getChildByTag(222),"CCSprite")
            if isFree then
                if btn3==nil then
                    G_addSp(self.oneEquipBtn, ccp(0,0), "newUI_btn10.png", {anchorCcp=ccp(0,0), childNum=0, tag=222})
                else
                    btn3:setVisible(true)
                end
            elseif isFree==false and btn3 then
                btn3:setVisible(false)
            end
        end
    end
end

--展示英雄动画,addItemStr额外增加的奖励的描述（目前是为审核版本做的更改）
function heroAndEquipGetDialog:showHero(reward,oldHeroList,addItemStr)
    if reward then
        local rewardTb=FormatItem(reward)
        local award=rewardTb[1]
        if award then
            if award.type=="h" then
                local type,heroIsExist,addNum=heroVoApi:getNewHeroData(award,oldHeroList)
                G_recruitShowHero(type,award,self.layerNum+1,heroIsExist,addNum,nil,addItemStr)

                if award.eType=="h" and heroIsExist==false then
                    heroVoApi:getNewHeroChat(award.key)
                end

            else
                G_addPlayerAward(award.type,award.key,award.id,award.num,false,true)
                G_recruitShowHero(3,award,self.layerNum+1,nil,nil,nil,addItemStr)
            end
        end
    end
end

function heroAndEquipGetDialog:showHero_equip(reward,oldHeroList)
    if reward then
        local rewardTb=FormatItem(reward)
        local award=rewardTb[1]
        if award then
            if award.type=="h" then
                local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(award,oldHeroList)
                self:showOneSearch(4,award,self.layerNum+1,heroIsExist,addNum,nil,newProductOrder)

                if award.eType=="h" and heroIsExist==false then
                    heroVoApi:getNewHeroChat(award.key)
                end

                if heroVoApi:heroHonorIsOpen()==true then
                    local hid
                    if award.eType=="h" then 
                        hid=award.key
                    elseif award.eType=="s" then
                        hid=heroCfg.soul2hero[award.key]
                    end 
                    if hid and heroVoApi:getIsHonored(hid)==true then
                        local pid=heroCfg.getSkillItem
                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                        bagVoApi:addBag(id,addNum)
                    end
                end
            else
                G_addPlayerAward(award.type,award.key,award.id,award.num,false,true)
                self:showOneSearch(4,award,self.layerNum+1)
            end
        end
    end
end

function heroAndEquipGetDialog:showTenSearch(reward)
    if self.bgLayer==nil then
        do return end
    end
    if(self.rateBtn)then
        self.rateBtn:setVisible(false)
    end

    if self.tenHuaBg==nil then
        local function callback()
            if self.isAction==false then
                for k,v in pairs(self.spTb) do
                    v[1]:stopAllActions()
                    v[1]:setScale(v[2])
                    self.isAction=true

                    if self.guangSpTb[k] then
                        self.guangSpTb[k]:stopAllActions()
                        self.guangSpTb[k]:setScale(1)
                        local rotateBy = CCRotateBy:create(4,360)
                        local reverseBy = rotateBy:reverse()
                        self.guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                        -- guangSpTb[k]:runAction(CCRepeatForever:create(rotateBy))
                    end

                    if self.guangSpTb2[k] then
                        self.guangSpTb2[k]:stopAllActions()
                        self.guangSpTb2[k]:setScale(1)
                        local rotateBy = CCRotateBy:create(4,360)
                        -- local reverseBy = rotateBy:reverse()
                        -- self.guangSpTb2[k]:runAction(CCRepeatForever:create(reverseBy))
                        self.guangSpTb2[k]:runAction(CCRepeatForever:create(rotateBy))
                    end
                    
                end
                self.againBtn:setVisible(true)
                self.okBtn:setVisible(true)
            end
        end
        self.tenHuaBg=LuaCCSprite:createWithFileName("public/hero/heroequip/equipLabBigBg.jpg",callback)
        self.tenHuaBg:setAnchorPoint(ccp(0,0))
        -- self.tenHuaBg:setPosition(ccp(0,0))
        self.bgLayer:addChild(self.tenHuaBg,10)
        -- self.tenHuaBg:setColor(ccc3(150, 150, 150))
        self.tenHuaBg:setScaleX(G_SW/self.tenHuaBg:getContentSize().width)
        self.tenHuaBg:setScaleY(G_SH/self.tenHuaBg:getContentSize().height)
        self.tenHuaBg:setPosition(0,0)
        self.tenHuaBg:setTouchPriority(-(self.layerNum-1)*20-10)

        self.tenSearchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
        self.bgLayer:addChild(self.tenSearchBg,10)
        self.tenSearchBg:setAnchorPoint(ccp(0,0))
        -- self.tenSearchBg:setColor(ccc3(150, 150, 150))
        self.tenSearchBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-100))
        self.tenSearchBg:setPosition(0,0)
        self.tenSearchBg:setTouchPriority(-(self.layerNum-1)*20-10)
        self.tenSearchBg:setOpacity(0)
    else
        self.tenSearchBg:setPosition(0,0)
        self.tenSearchBg:setVisible(true)

        self.tenHuaBg:setPosition(0,0)
        self.tenHuaBg:setVisible(true)

    end

    local propKey = heroEquipAwakeShopCfg.buyitem
    local name,pic,desc=getItem(propKey,"p")
    local titleLb = GetTTFLabelWrap(getlocal("equip_getReward",{name .. "*" .. 10}),G_t4,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(320,self.tenSearchBg:getContentSize().height-70))
    self.tenSearchBg:addChild(titleLb)
    -- titleLb:setColor(G_ColorYellow2)

    self.isAction = false

    local spTb={}
    local guangSpTb={}
    local guangSpTb2={}
    local subH = 170
    if G_isIphone5()==true then
        subH=190
    elseif G_isIphoneX() == true then
        subH=240
    end
    local nameSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" and G_getCurChoseLanguage()~="ko" then
        nameSize = 18
    end
    for k,v in pairs(reward) do
        
        local i=math.ceil(k/3)
        local j=k%3
        if j==0 then
            j=3
        end

        local sp,spScale = G_getItemIcon(v,100,false,nil,nil,nil,nil,nil,nil,nil,100)
        self.tenSearchBg:addChild(sp,4)
       
        -- sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
        if k==10 then
            sp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
        end

        local nameLb = GetTTFLabelWrap(v.name .. "x" .. v.num,G_t11,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setPosition(ccp(sp:getContentSize().width/2,-30))
        sp:addChild(nameLb)
        sp:setScale(0.0001)
        table.insert(spTb,{sp,spScale})

       

        local flag = self:isAddHuangguang(v.key)
        if flag == true then
            -- 按钮点击加粒子特效
            -- local guangSp = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            self.tenSearchBg:addChild(guangSp,1)
            guangSp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            if k==10 then
                guangSp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            end
            guangSp:setScale(0.0001)
            guangSpTb[k]=guangSp

            -- local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            local guangSp = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            self.tenSearchBg:addChild(guangSp,20)
            guangSp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            if k==10 then
                guangSp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            end
            guangSp:setScale(0.0001)
            guangSpTb2[k]=guangSp
        end
    end

    for k,v in pairs(spTb) do
        local time = (k-1)*0.7

         if guangSpTb[k] then
            local delay=CCDelayTime:create(time)
            local scaleTo1 = CCScaleTo:create(0.5,1.2)
            local scaleTo2 = CCScaleTo:create(0.1,1)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)

            local function callback()
                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                -- guangSpTb[k]:runAction(CCRepeatForever:create(rotateBy))
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            guangSpTb[k]:runAction(seq)
        end


         if guangSpTb2[k] then
            local delay=CCDelayTime:create(time)
            local scaleTo1 = CCScaleTo:create(0.6,1.2)
            local scaleTo2 = CCScaleTo:create(0.1,1)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)

            local function callback()
                local rotateBy = CCRotateBy:create(4,360)
                -- local reverseBy = rotateBy:reverse()
                -- guangSpTb2[k]:runAction(CCRepeatForever:create(reverseBy))
                guangSpTb2[k]:runAction(CCRepeatForever:create(rotateBy))
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            guangSpTb2[k]:runAction(seq)
        end



        local delay=CCDelayTime:create(time)
        local scaleTo1 = CCScaleTo:create(0.3,v[2] + 0.2)
        local scaleTo2 = CCScaleTo:create(0.05,v[2])
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        if k==10 then
            local function callback()
                self.isAction=true
                self.againBtn:setVisible(true)
                self.okBtn:setVisible(true)
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)
        end
        local seq=CCSequence:create(acArr)
        v[1]:runAction(seq)
    end

    self.guangSpTb=guangSpTb
    self.guangSpTb2=guangSpTb2
    self.spTb=spTb

    local function ok()
        self.tenSearchBg:setPosition(ccp(0,999999))
        self.tenSearchBg:setVisible(false)
        self.tenSearchBg:removeAllChildrenWithCleanup(true)

        self.tenHuaBg:setPosition(ccp(0,999999))
        self.tenHuaBg:setVisible(false)

        if(self.rateBtn)then
            self.rateBtn:setVisible(true)
        end
    end

    local subWidth=160
    local okItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",ok,nil,getlocal("confirm"),G_t8,100)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum+1)*20-1)
    okBtn:setAnchorPoint(ccp(0.5,0.5))
    okBtn:setPosition(ccp(320-subWidth,50))
    self.tenSearchBg:addChild(okBtn)
    okBtn:setVisible(false)
    self.okBtn=okBtn
    local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
    okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))

    local function tenCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function lotteryHandler(fn,data)
            local oldHeroList=heroVoApi:getHeroList()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.equip and sData.data.equip.report then
                    local reward = {}
                    for k,v in pairs(sData.data.equip.report) do
                        local item = FormatItem(v[1])
                        table.insert(reward,item[1])
                        G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num)
                    end
                    self:showTenSearch(reward)
                end
                local id = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                bagVoApi:addBag(id,10)
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                end

                playerVoApi:setGems(playerVoApi:getGems() - self.lotteryTenGold)

                self:refreshVisible()
            end
        end
        
        if playerVoApi:getGems()<self.lotteryTenGold then 
            GemsNotEnoughDialog(nil,nil,self.lotteryTenGold-playerVoApi:getGems(),self.layerNum+1,self.lotteryTenGold)
            do
                return
            end
        end
        
        if base.harmonyversion == 1 then
            self.tenSearchBg:removeAllChildrenWithCleanup(true)
            socketHelper:equipLottery(3,nil,lotteryHandler)
        else
            local function sureCallback( ... )
                self.tenSearchBg:removeAllChildrenWithCleanup(true)
                socketHelper:equipLottery(3,nil,lotteryHandler)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallback,getlocal("dialog_title_prompt"),getlocal("sure_To_lottery_heroEquip",{self.lotteryTenGold}),nil,self.layerNum+2)
        end
    end
    local itemStr = getlocal("heroEquip_again")
    if base.harmonyversion == 1 then
        itemStr = getlocal("harmony_heroEquip_again")
    end
    local againItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",tenCallback,nil,itemStr,G_t8,100)
    local againBtn=CCMenu:createWithItem(againItem)
    againBtn:setTouchPriority(-(self.layerNum+1)*20-1)
    againBtn:setAnchorPoint(ccp(0.5,0.5))
    againBtn:setPosition(ccp(320+subWidth,50))
    self.tenSearchBg:addChild(againBtn)
    againBtn:setVisible(false)
    self.againBtn=againBtn
    local againLabel = tolua.cast(againItem:getChildByTag(100),"CCLabelTTF")
    againLabel:setPosition(ccp(againItem:getContentSize().width/2,againItem:getContentSize().height/2 + 5))

    local moneyNode = CCNode:create()

    local goldIconSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIconSp2:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(goldIconSp2)

    local goldLb2 = GetTTFLabel(self.lotteryTenGold,G_t11)
    goldLb2:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(goldLb2)

    local moneyLabelWidth = goldIconSp2:getContentSize().width + goldLb2:getContentSize().width
    moneyNode:setContentSize(CCSizeMake(moneyLabelWidth,goldLb2:getContentSize().height))
    goldIconSp2:setPosition(ccp(0,moneyNode:getContentSize().height/2))
    goldLb2:setPosition(ccp(goldIconSp2:getContentSize().width,moneyNode:getContentSize().height/2))

    moneyNode:setPosition(ccp((againItem:getContentSize().width - moneyLabelWidth)/2,againItem:getContentSize().height+10))
    moneyNode:setAnchorPoint(ccp(0,0.5))
    againItem:addChild(moneyNode)


    if G_isIphone5()==true or G_isIphoneX() == true then
        okBtn:setPosition(ccp(320-subWidth,150))
        againBtn:setPosition(ccp(320+subWidth,150))
    end

end

function heroAndEquipGetDialog:showOneSearch(type,item,layerNum,heroIsExist,addSoulNum,callback,newProductOrder,score)
    if self.myLayer==nil then
        self.myLayer=CCLayer:create()
        self.bgLayer:addChild(self.myLayer,layerNum)
    end
   
    if(self.rateBtn)then
        self.rateBtn:setVisible(false)
    end

    local layer = CCLayer:create()
    self.myLayer:addChild(layer,2)

    local function callback()
     
    end
    local diPic = "public/hero/heroequip/equipLabBigBg.jpg"
    local sceneSp=LuaCCSprite:createWithFileName(diPic,callback)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    self.myLayer:addChild(sceneSp)
    sceneSp:setScaleX(G_SW/G_getW(sceneSp))
    sceneSp:setScaleY(G_SH/G_getH(sceneSp))
    
    local function showParticle1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,10)

        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS2,11)
    end

    local function showParticle2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,12)
    end

    local function callback2()
        local mIcon
        if item.type=="h" then
            if item.eType=="h" then
                mIcon=heroVoApi:getHeroIcon(item.key,item.num)
            else
                mIcon=heroVoApi:getHeroIcon(item.key,1,false)
            end
        else
            mIcon=G_getItemIcon(item,100,false,layerNum)
        end
        if mIcon then
            local function callback3()
                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.5)
                layer:addChild(starParticleS,20)
                

                local particleName = "public/superEquip/superEquipGetyellow.plist"
                local starParticleS = CCParticleSystemQuad:create(particleName)
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.8)
                layer:addChild(starParticleS)

                local descStr=""
                local nameStr=item.name or ""
                if item.type=="h" and item.eType=="h" then
                else
                    nameStr=nameStr.."x"..item.num
                end
                if type==1 then
                    descStr=getlocal("getNewHeroDesc")
                elseif type==2 then
                    descStr=getlocal("getNewSoulDesc")
                elseif type==4 then
                    local propKey = heroEquipAwakeShopCfg.buyitem
                    local name,pic,desc=getItem(propKey,"p")
                    descStr=getlocal("equip_getReward",{name .. "*" .. 1})
                else
                    descStr=getlocal("getNewPropDesc")
                end
                local lb=GetTTFLabelWrap(descStr,G_t1,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(ccp(320,G_VisibleSizeHeight-150))
                -- lb:setColor(G_ColorYellowPro)
                layer:addChild(lb,11)

                local nameBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
                nameBg:setPosition(ccp(320,G_VisibleSizeHeight/2-80))
                layer:addChild(nameBg)

                local nameLb=GetTTFLabel(nameStr,G_t11)
                nameLb:setPosition(getCenterPoint(nameBg))
                -- nameLb:setColor(G_ColorYellowPro)
                nameBg:addChild(nameLb,11)

                if addSoulNum and addSoulNum>0 then
                    local hid
                    if item.type=="h" then
                        if item.eType=="h" then
                            hid=item.key
                        elseif item.eType=="s" then
                            hid=heroCfg.soul2hero[item.key]
                        end
                    end
                    local existStr=""
                    if hid and heroVoApi:getIsHonored(hid)==true and heroVoApi:heroHonorIsOpen()==true then
                        existStr=getlocal("hero_honor_recruit_honored_hero",{addSoulNum})
                    elseif type==1 and heroIsExist==true then
                        if newProductOrder then
                            existStr=getlocal("hero_breakthrough_desc",{newProductOrder})
                        else
                            existStr=getlocal("alreadyHasDesc",{addSoulNum})
                        end
                    end
                    if existStr and existStr~="" then
                        local existLb=GetTTFLabelWrap(existStr,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        existLb:setPosition(ccp(320,300))
                        -- existLb:setColor(G_ColorYellowPro)
                        layer:addChild(existLb,11)
                    end
                end
                if score and score~="" then
                        local scoreLb=GetTTFLabelWrap(getlocal("serverwar_get_point")..score,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        scoreLb:setPosition(ccp(320,350))
                        -- scoreLb:setColor(G_ColorYellowPro)
                        layer:addChild(scoreLb,777)
                end
                local function ok( ... )
                    self.myLayer:removeFromParentAndCleanup(true)
                    self.freeLb1=nil

                    self.propSp1=nil
                    self.propNumLb1=nil

                    self.goldSp1=nil
                    self.goldNumLb1=nil
                    self.myLayer=nil
                    if callback then
                        callback()
                    end
                    if(self.rateBtn)then
                        self.rateBtn:setVisible(true)
                    end
                end

                local subWidth=160
                local okItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",ok,nil,getlocal("confirm"),G_t8,100)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(1,0.5))
                okBtn:setPosition(ccp(320-subWidth,150))
                layer:addChild(okBtn,11)
                local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
                okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))

                local lotteryGold = heroEquipAwakeShopCfg.payTicketCost
                local function oneCallback()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end


                    local prop_pid = heroEquipAwakeShopCfg.payitem
                    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
                    local pid = nil
                    if bagVoApi:getItemNumId(id)>0 then
                        pid=1
                    end
                    local flag = heroEquipVoApi:checkIfHasFreeLottery()
                    local function lotteryHandler(fn,data)
                        local oldHeroList=heroVoApi:getHeroList()
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.equip and sData.data.equip.report then
                                self:showHero_equip(sData.data.equip.report[1][1],oldHeroList)
                            end
                            local getid = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                            
                            if sData and sData.data and sData.data.equip then
                                heroEquipVoApi:formatData(sData.data.equip)
                            end
               
                            if flag==true then
                                self.isToday=true
                            elseif pid==nil then
                                playerVoApi:setGems(playerVoApi:getGems() - lotteryGold)
                            else
                                bagVoApi:useItemNumId(id,1)

                            end
                            bagVoApi:addBag(getid,1)
                            if base.playIntegrateSwitch == 1 then
                                eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                            end
                            self:refreshVisible()

                        end
                    end
                    if flag==true then
                        layer:removeFromParentAndCleanup(true)
                        self.freeLb1=nil

                        self.propSp1=nil
                        self.propNumLb1=nil

                        self.goldSp1=nil
                        self.goldNumLb1=nil
                        socketHelper:equipLottery(1,nil,lotteryHandler)
                    else
                        if pid==nil then
                            
                            if playerVoApi:getGems()<lotteryGold then 
                                GemsNotEnoughDialog(nil,nil,lotteryGold-playerVoApi:getGems(),layerNum+1,lotteryGold)
                                do
                                    return
                                end
                            end
                            layer:removeFromParentAndCleanup(true)
                            self.freeLb1=nil

                            self.propSp1=nil
                            self.propNumLb1=nil

                            self.goldSp1=nil
                            self.goldNumLb1=nil
                            socketHelper:equipLottery(2,nil,lotteryHandler)
                        else
                            layer:removeFromParentAndCleanup(true)
                            self.freeLb1=nil

                            self.propSp1=nil
                            self.propNumLb1=nil

                            self.goldSp1=nil
                            self.goldNumLb1=nil
                            socketHelper:equipLottery(2,pid,lotteryHandler)
                        end
                        
                    end
                end
                local itemStr = getlocal("heroEquip_again")
                if base.harmonyversion == 1 then
                    itemStr = getlocal("harmony_heroEquip_again")
                end
                local againItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",oneCallback,nil,itemStr,G_t8,100)
                local againBtn=CCMenu:createWithItem(againItem)
                againBtn:setTouchPriority(-(self.layerNum+1)*20-2)
                againBtn:setAnchorPoint(ccp(0.5,0.5))
                againBtn:setPosition(ccp(320+subWidth,150))
                layer:addChild(againBtn,11)
                local againLabel = tolua.cast(againItem:getChildByTag(100),"CCLabelTTF")
                againLabel:setPosition(ccp(againItem:getContentSize().width/2,againItem:getContentSize().height/2 + 5))

                local height=againItem:getContentSize().height+10
                local freeLb = GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),G_t5,CCSizeMake(100, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                freeLb:setAnchorPoint(ccp(0.5,0.5))
                againItem:addChild(freeLb)
                freeLb:setPosition(ccp(againItem:getContentSize().width-140,height))
                self.freeLb1=freeLb


                local propSp=CCSprite:createWithSpriteFrameName("icon_equip_lab.png")
                propSp:setPosition(ccp(againItem:getContentSize().width-150,height))
                againItem:addChild(propSp)
                propSp:setScale(0.4)
                self.propSp1=propSp

                local prop_pid = heroEquipAwakeShopCfg.payitem
                local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

                local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
                local propNumLb = GetTTFLabelWrap(propStr,G_t11,CCSizeMake(80, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                propNumLb:setAnchorPoint(ccp(0,0.5))
                againItem:addChild(propNumLb)
                propNumLb:setPosition(ccp(propSp:getPositionX()+propSp:getContentSize().width*0.4/2,propSp:getPositionY()))
                self.propNumLb1=propNumLb

                local moneyNode = CCNode:create()

                local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
                goldSp:setAnchorPoint(ccp(0,0.5))
                moneyNode:addChild(goldSp)
                self.goldSp1=goldSp

                local goldNumLb = GetTTFLabel(lotteryGold,G_t11)
                goldNumLb:setAnchorPoint(ccp(0,0.5))
                moneyNode:addChild(goldNumLb)
                self.goldNumLb1=goldNumLb

                local moneyLabelWidth = goldSp:getContentSize().width + goldNumLb:getContentSize().width
                moneyNode:setContentSize(CCSizeMake(moneyLabelWidth,goldNumLb:getContentSize().height))
                goldSp:setPosition(ccp(0,moneyNode:getContentSize().height/2))
                goldNumLb:setPosition(ccp(goldSp:getContentSize().width,moneyNode:getContentSize().height/2))

                moneyNode:setPosition(ccp((againItem:getContentSize().width - moneyLabelWidth)/2,againItem:getContentSize().height+10))
                moneyNode:setAnchorPoint(ccp(0,0.5))
                againItem:addChild(moneyNode)

                self:refreshVisible2()
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    local callFunPar1=CCCallFunc:create(showParticle1)
    local callFunPar2=CCCallFunc:create(showParticle2)

    local callFunc2=CCCallFunc:create(callback2)

    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(callFunPar1)
    acArr:addObject(delay)
    acArr:addObject(callFunPar2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function heroAndEquipGetDialog:isAddHuangguang(key)
    local canReward = heroEquipAwakeShopCfg.canReward
    local reward = FormatItem(canReward)
    for k,v in pairs(reward) do
        if v.key==key then
            return true
        end
    end
    return false
end

function heroAndEquipGetDialog:refreshVisible()
    self:tick()
end

function heroAndEquipGetDialog:refreshVisible2()

    local prop_pid = heroEquipAwakeShopCfg.payitem
    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

    if self.freeLb1==nil or self.propSp1==nil or self.propNumLb1==nil or self.goldSp1==nil or self.goldNumLb1==nil then
        return
    end

    if heroEquipVoApi:checkIfHasFreeLottery()==true then
        self.freeLb1:setVisible(true)

        self.propSp1:setVisible(false)
        self.propNumLb1:setVisible(false)

        self.goldSp1:setVisible(false)
        self.goldNumLb1:setVisible(false)

    elseif bagVoApi:getItemNumId(id)>0 then
        self.freeLb1:setVisible(false)

        self.propSp1:setVisible(true)
        self.propNumLb1:setVisible(true)

        self.goldSp1:setVisible(false)
        self.goldNumLb1:setVisible(false)

        local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
        self.propNumLb1:setString(propStr)
    else
        self.freeLb1:setVisible(false)

        self.propSp1:setVisible(false)
        self.propNumLb1:setVisible(false)

        self.goldSp1:setVisible(true)
        self.goldNumLb1:setVisible(true)

    end

end

