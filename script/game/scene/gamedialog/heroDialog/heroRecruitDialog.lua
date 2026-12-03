
heroRecruitDialog=commonDialog:new()

function heroRecruitDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.expandIdx={}
    self.layerNum=layerNum

    self.recruitItem1=nil
    self.recruitItem2=nil
    self.recruitItem3=nil
    self.leftTimeLb1=nil
    self.leftTimeLb2=nil

    self.btnState2 = nil
    self.recruitItem22=nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    return nc
end

--设置或修改每个Tab页签
function heroRecruitDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

--设置对话框里的tableView
function heroRecruitDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
    self:initBgLayer()

    self.btnState2 = -1
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-370+35),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(15,30))
    self.bgLayer:addChild(self.tv,1)

    self.tv:setMaxDisToBottomOrTop(200)
end


function heroRecruitDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 3
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,270)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index=idx+1

        -- local str1="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        -- str1=str1.."啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        -- local str2="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        
        local cellWidth=self.bgLayer:getContentSize().width-30
        local cellHeight=270

        local lbSize=G_t5
        local addHeight=0
        local reY = 60
        -- if G_isIphone5() then
        --    reY = 80+20+10-40
        --    addHeight = 50+40
        -- end

        local function touch( ... )
      
        end
        local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(40, 40, 10, 10),touch)
        descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,200+addHeight))
        descBg:setAnchorPoint(ccp(0.5,1))
        descBg:setPosition(ccp(cellWidth/2,cellHeight-reY))
        cell:addChild(descBg,1)
        local eLbSize=G_t4
        local tabStr=""
        if idx==0 then
            tabStr=getlocal("commonRecruit")
            if G_getBHVersion()==2 then
                tabStr=getlocal("newcommonRecruit")
            end
        elseif idx==1 then
            tabStr=getlocal("eliteRecruit")
            if G_getBHVersion()==2 then
                tabStr=getlocal("neweliteRecruit")
            end
        else
            tabStr=getlocal("continuousRecruit")
            if G_getBHVersion()==2 then
                tabStr=getlocal("newcontinuousRecruit")
            end

        end
        local tabPicName,tabPicNameDown = G_getTabPicName(3)
        local titleItem=GetButtonItem(tabPicName, tabPicNameDown,tabPicNameDown,touch,1,tabStr,G_t4)
        local recruitMenu=CCMenu:createWithItem(titleItem)
        recruitMenu:setPosition(ccp(titleItem:getContentSize().width/2,descBg:getContentSize().height+titleItem:getContentSize().height/2))
        recruitMenu:setTouchPriority(-(self.layerNum-1)*20-1)
        descBg:addChild(recruitMenu,3)
        
        if G_getBHVersion() ==2 then
            if idx ==1 then
                local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
                local coutNums = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))

                if coutNums ==nil or tonumber(coutNums)<1 then
                    coutNums =0
                end
                 self.tenCountsLb1 = GetTTFLabelWrap(getlocal("dailyTenCounts",{coutNums}),G_t8,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                self.tenCountsLb1:setAnchorPoint(ccp(0,0.5))
                self.tenCountsLb1:setPosition(ccp(titleItem:getContentSize().width*0.9+50,descBg:getContentSize().height+titleItem:getContentSize().height/2))
                descBg:addChild(self.tenCountsLb1,2)
            elseif idx ==2  then
                local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
                local coutNums = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))

                if coutNums ==nil or tonumber(coutNums)<1 then
                    coutNums =0
                end
                 self.tenCountsLb2 = GetTTFLabelWrap(getlocal("dailyTenCounts",{coutNums}),G_t8,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                self.tenCountsLb2:setAnchorPoint(ccp(0,0.5))
                self.tenCountsLb2:setPosition(ccp(titleItem:getContentSize().width*0.9+50,descBg:getContentSize().height+titleItem:getContentSize().height/2))
                descBg:addChild(self.tenCountsLb2,2)
            end
        end

        if idx==0 or idx==1 then
            local tipSpace=30
            local tipDescSp =LuaCCScale9Sprite:createWithSpriteFrameName("recruitDialog.png",CCRect(70, 50, 5, 5),touch)
            tipDescSp:setContentSize(CCSizeMake((descBg:getContentSize().width-titleItem:getContentSize().width)-tipSpace*2,80))
            tipDescSp:setAnchorPoint(ccp(0,0))
            tipDescSp:setPosition(ccp(titleItem:getContentSize().width+tipSpace,descBg:getContentSize().height-20))
            descBg:addChild(tipDescSp,3)

            local hid
            local productOrder
            if idx==0 then
                hid=heroCfg.left[1]
                productOrder=heroCfg.left[2]
            elseif idx==1 then
                hid=heroCfg.right[1]
                productOrder=heroCfg.right[2]
            end
            local nameStr=getlocal(heroListCfg[hid].heroName)
            -- local firstDescLb=GetTTFLabelWrap(str1,lbSize,CCSizeMake(tipDescSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            local tips = getlocal("firstRecruitDesc",{nameStr})
            if G_getBHVersion() == 2 then
                tips = getlocal("firstRecruitDesc1",{nameStr})
            end
            local firstDescLb=GetTTFLabelWrap(tips,G_t5,CCSizeMake(tipDescSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            firstDescLb:setPosition(ccp(tipDescSp:getContentSize().width/2,tipDescSp:getContentSize().height-25))
            tipDescSp:addChild(firstDescLb)
            -- firstDescLb:setColor(G_ColorYellowPro)
            if heroVoApi:getHeroGuide(idx+1)==0 then
                tipDescSp:setVisible(true)
            else
                tipDescSp:setVisible(false)
            end
        end

        local capInSet = CCRect(20, 20, 10, 10)

        local spriteIcon=CCSprite:createWithSpriteFrameName("heroRecruitBox"..index..".png")
        local heroSp
        if idx==0 then
            local iconImageStr = "commonRecruitIcon.png"
            if G_getBHVersion()==2 then
                iconImageStr ="SpecialBox.png"
            end
            heroSp=CCSprite:createWithSpriteFrameName(iconImageStr)
        elseif idx==1 then
            local iconImageStr = "eliteRecruitIcon.png"
            if G_getBHVersion()==2 then
                iconImageStr ="expBook2.png"
            end
            heroSp=CCSprite:createWithSpriteFrameName(iconImageStr)
        else
            local iconImageStr = "continuousDraw.png"
            if G_getBHVersion()==2 then
                iconImageStr ="expBook3.png"
            end
            heroSp=CCSprite:createWithSpriteFrameName(iconImageStr)
        end
        heroSp:addChild(spriteIcon)
        spriteIcon:setPosition(getCenterPoint(heroSp))
        heroSp:setAnchorPoint(ccp(0,0.5))
        heroSp:setPosition(10,(descBg:getContentSize().height)/2)
        descBg:addChild(heroSp,2)


        local lbXPos=spriteIcon:getContentSize().width+15+(descBg:getContentSize().width-spriteIcon:getContentSize().width-30)/2
        local numStr=""
        local color=G_textColor

        local goldSize=36
        local goldIcon
        local goldIcon2
        if idx==0 then
            local num=heroCfg.freeTicketLimit-(heroVoApi:getHeroInfo().commonLotteryNum or 0)
            -- numStr=getlocal("freeTimes")..":"..num.."/"..heroCfg.freeTicketLimit
            numStr=getlocal("scheduleChapter",{num,heroCfg.freeTicketLimit})
            if num==0 and heroVoApi:getHeroGuide(1)~=0 then
                color=G_notOwnedColor
            end
        else
            if idx==1 then
                numStr=heroCfg.payTicketCost
                if playerVoApi:getGems()<heroCfg.payTicketCost then
                    color=G_notOwnedColor
                end

                goldIcon2=CCSprite:createWithSpriteFrameName("IconGold.png")
                -- goldIcon2:setScale(goldSize/goldIcon2:getContentSize().width)

            else
                numStr=heroCfg.payTicketTenCost
                if playerVoApi:getGems()<heroCfg.payTicketTenCost then
                    color=G_notOwnedColor
                end
            end
            goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            goldIcon:setScale(goldSize/goldIcon:getContentSize().width)
            -- descBg2:addChild(goldIcon)
        end



        local btnScale=1
        local function recruitHandler()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if idx==0 then
                    local function lotteryCallback(fn,data)
                        local oldHeroList=heroVoApi:getHeroList()
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            self:refresh()
                            if sData.data.reward then
                                self:showHero(sData.data.reward,oldHeroList)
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
                            --bagVoApi:addBag(446,1)
                            heroVoApi:setHeroGuide(1,1)
                            self:refresh()
                            local reward={h={}}
                            reward.h[heroCfg.left[1]]=heroCfg.left[2]
                            self:showHero(reward,oldHeroList)
                            -- G_removeFlicker(self.recruitItem1)
                            self:removeAnimate(self.recruitItem1)
                        end
                    end

                    if heroVoApi:getHeroGuide(1)==0 then
                        socketHelper:heroAddhero(1,addheroCallback)
                    else
                        socketHelper:heroLottery(1,nil,lotteryCallback)
                    end
                elseif idx==1 then
                    local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                    local coutNums1 =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
                    if G_getBHVersion()==2 and coutNums1~=nil and coutNums1 >=10 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("upperTen"),nil,self.layerNum+1)
                        do return end 
                    end
                    local function callback(fn,data)
                        local oldHeroList=heroVoApi:getHeroList()
                        local oldIsFree=heroVoApi:isFreeAdvancedLottery()
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if G_getBHVersion()==2 then
                                bagVoApi:addBag(447,1)
                            end
                            --bagVoApi:addBag(447,1)
                            if oldIsFree~=0 then
                                playerVoApi:setGems(playerVoApi:getGems()-heroCfg.payTicketCost)
                            end
                            self:refresh()
                            if sData.data.reward then
                                local addItemForHarmony
                                if base.harmonyversion == 1 and sData.data.hReward then
                                    local haward = sData.data.hReward
                                    if haward and haward[1] then
                                        local hawardf = FormatItem(haward[1])[1]
                                        G_addPlayerAward(hawardf.type,hawardf.key,hawardf.id,hawardf.num,false,true)
                                        addItemForHarmony = getlocal("sh_activity_equipSearch_buy_award",{hawardf.name,hawardf.num})
                                    end                                    
                                end
                                self:showHero(sData.data.reward,oldHeroList,addItemForHarmony)
                            end
                            if base.playIntegrateSwitch == 1 then
                                eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                            end
                            if G_getBHVersion()==2 then

                                local dataKeys="hero_1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                                local timeNow1 =base.serverTime
                                CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow1))
                                CCUserDefault:sharedUserDefault():flush()

                                local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                                local coutNums1 =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
                                if coutNums1~=nil and coutNums1 <10 then
                                    coutNums1 =coutNums1+1
                                end
                                if coutNums1==nil then
                                    coutNums1=0
                                end
                                if self.tenCountsLb1 then
                                    self.tenCountsLb1:setString(getlocal("dailyTenCounts",{coutNums1}))
                                end
                                CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums1))
                                CCUserDefault:sharedUserDefault():flush()                                   
                            end
                        end
                    end
                    local function addheroCallback(fn,data)
                        local oldHeroList=heroVoApi:getHeroList()
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if G_getBHVersion()==2 then
                                bagVoApi:addBag(447,1)
                            end
                            heroVoApi:setHeroGuide(2,1)
                            self:refresh()
                            local reward={h={}}
                            reward.h[heroCfg.right[1]]=heroCfg.right[2]
                            self:showHero(reward,oldHeroList)  
                            -- G_removeFlicker(self.recruitItem2)
                            self:removeAnimate(self.recruitItem2) 
                            -- self.numLb2:setVisible(true)
                            -- goldIcon:setVisible(true)

                        end
                    end
                    if heroVoApi:getHeroGuide(2)==0 then
                        socketHelper:heroAddhero(2,addheroCallback)
                    else
                        if heroVoApi:isFreeAdvancedLottery()==0 then
                            socketHelper:heroLottery(2,1,callback)
                        else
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
                            elseif G_getBHVersion()==2 then
                               str = getlocal("neweliteRecruitCostGold",{heroCfg.payTicketCost})
                            end
                            
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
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
                            self:refresh()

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
                                    table.insert(content,{award=award,point=0,index=k})

                                    G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                                end

                                if content and SizeOfTable(content)>0 then
                                    local function confirmHandler(awardIdx)
                                    end
                                    local titleStr = getlocal("heroRecruitTotal")
                                    if G_getBHVersion()==2 then
                                        titleStr = getlocal("award")
                                    end
                                    smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),titleStr,content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,msgContent,nil,nil,nil,nil,nil,nil,addShowStr)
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

                    if playerVoApi:getGems()<heroCfg.payTicketTenCost then 
                        GemsNotEnoughDialog(nil,nil,heroCfg.payTicketTenCost-playerVoApi:getGems(),self.layerNum+1,heroCfg.payTicketTenCost)
                        do
                            return
                        end
                    end
                    local function onConfirm()
                        socketHelper:heroTenlottery(callback3)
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
            end
        end
        self["recruitItem"..index]=nil
        local lbSize=20
        if G_getCurChoseLanguage()=="ru" then
            lbSize=15
        end
        local recruitMenu=CCMenu:create()
        if index==1 then
                
            local str = getlocal("freeTimes")
            if G_getBHVersion()==2 then
                str = getlocal("newfreeTimes")
            end
            self["recruitItem"..index]=GetButtonItem("heroRecruitBtn1.png","heroRecruitBtn1Down.png","heroRecruitBtn1Down.png",recruitHandler,2,str,lbSize,11)
            local lb=tolua.cast(self["recruitItem"..index]:getChildByTag(11),"CCLabelTTF")
            lb:setPosition(ccp(self["recruitItem"..index]:getContentSize().width*btnScale*(1-1/8*5/2),self["recruitItem"..index]:getContentSize().height/2*btnScale))
            if heroVoApi:getHeroGuide(1)==0 then
                self:addAnimate(self.recruitItem1)
            end
        elseif index==2 then
            local str = getlocal("recruit")
            if G_getBHVersion()==2 then
                str=getlocal("buy")
            end

            self["recruitItem"..index]=GetButtonItem("heroRecruitBtn2.png","heroRecruitBtn2Down.png","heroRecruitBtn2Down.png",recruitHandler,2,str,lbSize,11)
            local lb=tolua.cast(self["recruitItem"..index]:getChildByTag(11),"CCLabelTTF")
            lb:setPosition(ccp(self["recruitItem"..index]:getContentSize().width*btnScale*(1-1/8*5/2),self["recruitItem"..index]:getContentSize().height/2*btnScale))
            if base.harmonyversion == 1 then
                self.recruitItem22 = nil
                local systemCfg = G_getShenHeAward("hero",true)
                local getPropItem = FormatItem(systemCfg)[1]
                str=getlocal("harmony_recruitGet",{numStr,getPropItem.name,1})

                self.recruitItem22=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",recruitHandler,index,str,lbSize,11)
                local lb=tolua.cast(self.recruitItem22:getChildByTag(11),"CCLabelTTF")
                lb:setPosition(ccp(self.recruitItem22:getContentSize().width*btnScale*0.6,self.recruitItem22:getContentSize().height*0.7*btnScale))
                
                local addStr =  getlocal("harmony_recruitSend",{1})                   
                local addLb = GetTTFLabel(addStr,G_t5)
                -- addLb:setColor(G_ColorYellow2)
                addLb:setAnchorPoint(ccp(0.5,0.5))
                addLb:setTag(6)
                self.recruitItem22:addChild(addLb)
                addLb:setPosition(ccp(self.recruitItem22:getContentSize().width*btnScale*0.6,self.recruitItem22:getContentSize().height * 0.35 *btnScale))
                self.recruitItem22:setScale(btnScale)
                recruitMenu:addChild(self.recruitItem22)
                self.recruitItem22:setPosition(ccp(14,10))
            end

            if heroVoApi:getHeroGuide(2)==0 then
                local str = getlocal("freeTimes")
                if G_getBHVersion()==2 then
                    str = getlocal("newfreeTimes")
                end

                lb:setString(str)
                -- G_addRectFlicker(self.recruitItem2, 4.4, 0.8)
                self:addAnimate(self.recruitItem2)
                -- self.numLb2:setVisible(false)
                -- goldIcon:setVisible(false)
            end
        else
            local tabStr
            if base.harmonyversion == 1 then
                local systemCfg = G_getShenHeAward("hero",true)
                local getPropItem = FormatItem(systemCfg)[1]
                tabStr = getlocal("harmony_recruitGet",{numStr,getPropItem.name,10})
                
                self["recruitItem"..index]=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",recruitHandler,index,tabStr,lbSize-2,11)
                local lb=tolua.cast(self["recruitItem"..index]:getChildByTag(11),"CCLabelTTF")
                lb:setPosition(ccp(self["recruitItem"..index]:getContentSize().width*btnScale*0.6,self["recruitItem"..index]:getContentSize().height * 0.7 *btnScale))
                
                local addStr=getlocal("harmony_recruitSend",{10})
                local addLb = GetTTFLabel(addStr,G_t6)
                -- addLb:setColor(G_ColorYellow2)
                addLb:setAnchorPoint(ccp(0.5,0.5))
                addLb:setTag(6)
                self["recruitItem"..index]:addChild(addLb)
                addLb:setPosition(ccp(self["recruitItem"..index]:getContentSize().width*btnScale*0.6,self["recruitItem"..index]:getContentSize().height * 0.35 *btnScale))

            else
                tabStr=getlocal("continuousRecruit")
                if G_getBHVersion()==2 then
                    tabStr=getlocal("newcontinuousRecruit")
                end
                self["recruitItem"..index]=GetButtonItem("heroRecruitBtn2.png","heroRecruitBtn2Down.png","heroRecruitBtn2Down.png",recruitHandler,2,tabStr,lbSize,11)
                local lb=tolua.cast(self["recruitItem"..index]:getChildByTag(11),"CCLabelTTF")
                lb:setPosition(ccp(self["recruitItem"..index]:getContentSize().width*btnScale*(1-1/8*5/2),self["recruitItem"..index]:getContentSize().height/2*btnScale))
            end
        end
        self["recruitItem"..index]:setScale(btnScale)
        -- local recruitMenu=CCMenu:createWithItem(self["recruitItem"..index])
        recruitMenu:addChild(self["recruitItem"..index])
        recruitMenu:setPosition(ccp(cellWidth-self["recruitItem"..index]:getContentSize().width/2*btnScale-20,self["recruitItem"..index]:getContentSize().height/2*btnScale+10))
        recruitMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        descBg:addChild(recruitMenu)

        self["numLb"..index]=nil
        self["numLb"..index]=GetTTFLabel(numStr,lbSize)
        self["recruitItem"..index]:addChild(self["numLb"..index])
        self["numLb"..index]:setColor(color)

        local mPos=self["recruitItem"..index]:getContentSize().width*btnScale*(3/8/2)-5
        local mHeight=self["recruitItem"..index]:getContentSize().height/2*btnScale
        if goldIcon then
            goldIcon:setPosition(ccp(mPos-22,mHeight))
            self["recruitItem"..index]:addChild(goldIcon)
            self["numLb"..index]:setPosition(ccp(mPos+12,mHeight))
        else
            self["numLb"..index]:setPosition(ccp(mPos,mHeight))
        end

        if index == 2 and goldIcon2 and self.recruitItem22 then
            goldIcon2:setAnchorPoint(ccp(0.5,0.5))
            goldIcon2:setScale(1.5)
            goldIcon2:setPosition(ccp(40,self.recruitItem22:getContentSize().height/2*btnScale))
            self.recruitItem22:addChild(goldIcon2)
        elseif index == 3 and base.harmonyversion == 1 then
            goldIcon:setAnchorPoint(ccp(0.5,0.5))
            goldIcon:setScale(1.5)
            goldIcon:setPosition(ccp(40,mHeight))
            self["numLb"..index]:setVisible(false)
        end
        


        if index<=2 then
            self["leftTimeLb"..index]=nil
            -- self["leftTimeLb"..index]=GetTTFLabelWrap(str2,lbSize,CCSizeMake(descBg:getContentSize().width-spriteIcon:getContentSize().width-40,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            self["leftTimeLb"..index]=GetTTFLabelWrap(getlocal("leftTime",{1}),G_t5,CCSizeMake(descBg:getContentSize().width-spriteIcon:getContentSize().width-40,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            self["leftTimeLb"..index]:setAnchorPoint(ccp(1,0.5))
            self["leftTimeLb"..index]:setPosition(ccp(descBg:getContentSize().width-20,descBg:getContentSize().height-22))
            descBg:addChild(self["leftTimeLb"..index])
            -- self["leftTimeLb"..index]:setColor(G_ColorYellowPro)

            local lineSp =CCSprite:createWithSpriteFrameName("heroRecruitLine.png");
            lineSp:setAnchorPoint(ccp(1,0.5))
            -- lineSp:setScaleX(1000/lineSp:getContentSize().width)
            lineSp:setScaleX((descBg:getContentSize().width-spriteIcon:getContentSize().width-10)/lineSp:getContentSize().width)
            lineSp:setPosition(ccp(descBg:getContentSize().width-10,descBg:getContentSize().height-44))
            descBg:addChild(lineSp,2)
        end

        -- local desLabel=GetTTFLabelWrap(str1,20,CCSizeMake(descBg:getContentSize().width-spriteIcon:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)en
        local descStr=""
        if idx==0 then
            descStr=getlocal("commonRecruitDesc")
            if G_getBHVersion()==2 then
                descStr=getlocal("newcommonRecruitDesc")
            end

        elseif idx==1 then
            descStr=getlocal("eliteRecruitDesc")
            if G_getBHVersion()==2 then
                descStr=getlocal("neweliteRecruitDesc")
            end

        else
            descStr=getlocal("continueRecruitDesc")
            if G_getBHVersion()==2 then
                descStr=getlocal("newcontinueRecruitDesc")
            end

        end
        local desLabel=GetTTFLabelWrap(descStr,G_t6,CCSizeMake(descBg:getContentSize().width-spriteIcon:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        desLabel:setAnchorPoint(ccp(0.5,0.5))
        desLabel:setPosition(ccp(lbXPos,(descBg:getContentSize().height-44-self["recruitItem"..index]:getContentSize().height*btnScale-10)/2+self["recruitItem"..index]:getContentSize().height*btnScale+10))
        descBg:addChild(desLabel)
        -- desLabel:setColor(G_ColorYellowPro)

        if idx==2 then
            self:tick()
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function heroRecruitDialog:addAnimate(item)
    local function nilFunc()
    end
    local halo=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),nilFunc)
    halo:setContentSize(CCSize(item:getContentSize().width+20,item:getContentSize().height + 20))
    halo:setIsSallow(true)
    halo:setPosition(ccp(item:getContentSize().width/2 - 1, item:getContentSize().height/2 + 1))
    halo:setTag(5)
    item:addChild(halo)

    local fadeOut = CCFadeTo:create(0.8,60)
    local fadeIn = CCFadeTo:create(0.8,255)
        
    local seq=CCSequence:createWithTwoActions(fadeIn,fadeOut)
    halo:runAction(CCRepeatForever:create(seq))
end

function heroRecruitDialog:removeAnimate(item)
    local halo = item:getChildByTag(5)
    if halo then
        halo:stopAllActions()
        halo:removeFromParentAndCleanup(true)
        halo = nil
    end
end

function heroRecruitDialog:initBgLayer()
    -- local str1="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    -- str1=str1.."啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    -- local str2="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local function touch( ... )
      
    end
    local wSacle=0.70
    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(40, 40, 10, 10),touch)
    descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,150))
    descBg:setAnchorPoint(ccp(0.5,1))
    descBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-130-15))
    self.bgLayer:addChild(descBg,1)
    local womanSp=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
    womanSp:setAnchorPoint(ccp(0,0))
    womanSp:setPosition(ccp(5,10))
    womanSp:setScale(wSacle)
    descBg:addChild(womanSp)

    -- local desTv, desLabel = G_LabelTableView(CCSizeMake(descBg:getContentSize().width-womanSp:getContentSize().width*wSacle-20,descBg:getContentSize().height-10),str1,25,kCCTextAlignmentLeft)
    local tips = getlocal("hero_recruit_desc")
    if G_getBHVersion() == 2 then
        tips = getlocal("activityWillOpen")
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(descBg:getContentSize().width-womanSp:getContentSize().width*wSacle-20-100,descBg:getContentSize().height-20),tips,G_t5,kCCTextAlignmentLeft)
    descBg:addChild(desTv)
    desTv:setPosition(ccp(womanSp:getContentSize().width*wSacle+10,10))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(200)
    -- desLabel:setColor(G_ColorYellowPro)

    G_addHistoryBtn(1,descBg,self.layerNum,G_VisibleSizeWidth-80,descBg:getContentSize().height*0.5)

    G_addRateBtn(self.bgLayer,"xrzm",self.layerNum)
end

--展示英雄动画,addItemStr额外增加的奖励的描述（目前是为审核版本做的更改）
function heroRecruitDialog:showHero(reward,oldHeroList,addItemStr)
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


--点击tab页签 idx:索引
function heroRecruitDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function heroRecruitDialog:doUserHandler()

end


function heroRecruitDialog:refresh()
    if self then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        self.btnState2 = -1
        self:awardConditions()
    end
end

function heroRecruitDialog:awardConditions()
    local isCanLottery,timeStr=heroVoApi:isCanCommonLottery()
    if isCanLottery==0 or heroVoApi:getHeroGuide(1)==0 then
        if self.recruitItem1 then
            self.recruitItem1:setEnabled(true)
        end
        if self.leftTimeLb1 then
            local str = getlocal("freeRecruit")
            if G_getBHVersion()==2 then
                str=getlocal("newfreeRecruit")
            end
            self.leftTimeLb1:setString(str)
        end
    else
        if self.recruitItem1 then
            self.recruitItem1:setEnabled(false)
        end
        if self.leftTimeLb1 then
            if isCanLottery==1 then
                self.leftTimeLb1:setString(getlocal("todayNumCost"))
            elseif timeStr then
                self.leftTimeLb1:setString(getlocal("leftTime",{timeStr}))
            end
        end
    end

    if self.leftTimeLb2 then
        local isFree,timeStr2=heroVoApi:isFreeAdvancedLottery()
        local btnState = -1--0免费，1不免费
        if isFree==0 or heroVoApi:getHeroGuide(2)==0 then
            btnState = 0
        elseif timeStr2 then
            self.leftTimeLb2:setString(getlocal("leftTime",{timeStr2}))
            btnState = 1
        end
        if self.btnState2 ~= btnState then
            self.btnState2 = btnState
            if btnState==0 then
                local str = getlocal("freeRecruit")
                if G_getBHVersion()==2 then
                    str=getlocal("newfreeRecruit")
                end
                self.leftTimeLb2:setString(str)
                if self.recruitItem2 then
                    local str = getlocal("freeTimes")
                    if G_getBHVersion()==2 then
                        str = getlocal("newfreeTimes")
                    end
                    local lb=tolua.cast(self.recruitItem2:getChildByTag(11),"CCLabelTTF")
                    lb:setString(str)
                end
                if self.recruitItem2 then
                    self.recruitItem2:setVisible(true)
                    self.recruitItem2:setEnabled(true)
                end

                if self.recruitItem22 then
                    self.recruitItem22:setVisible(false)
                    self.recruitItem22:setEnabled(false)
                end
            else
                if base.harmonyversion==1 and self.recruitItem22 then
                    self.recruitItem22:setVisible(true)
                    self.recruitItem22:setEnabled(true)
                    if self.recruitItem2 then
                        self.recruitItem2:setVisible(false)
                        self.recruitItem2:setEnabled(false)
                    end
                elseif self.recruitItem2 then
                    local lb=tolua.cast(self.recruitItem2:getChildByTag(11),"CCLabelTTF")
                    lb:setString(getlocal("recruit"))
                    if G_getBHVersion()==2 then
                        local str=getlocal("buy")
                        lb:setString(str)
                    end
                end
            end
        end
    end
end

function heroRecruitDialog:tick()
    if G_getBHVersion()==2 then
        local dataKey="hero_1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
        local timeNow1 = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
        if timeNow1 ==nil then
            timeNow1=0
        end
        if G_isToday(timeNow1)==false then
            local coutNums1 =0
            if self.tenCountsLb1 then
                self.tenCountsLb1:setString(getlocal("dailyTenCounts",{coutNums1}))
            end
            local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums1))
            CCUserDefault:sharedUserDefault():flush()
        else
            local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local coutNums1=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
            if coutNums1=="" then
                coutNums1=0
            end
            if self.tenCountsLb1 then
                self.tenCountsLb1:setString(getlocal("dailyTenCounts",{coutNums1}))
            end
        end
        local dataKey="hero_2TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
        local timeNow2 = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
        if timeNow2 ==nil then
            timeNow2=0
        end
        if G_isToday(timeNow2)==false then

            local coutNums2 =0
            if self.tenCountsLb2 then
                self.tenCountsLb2:setString(getlocal("dailyTenCounts",{coutNums2}))
            end
            local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums2))
            CCUserDefault:sharedUserDefault():flush()
        else
            local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local coutNums2=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
            if coutNums2=="" then
                coutNums2=0
            end
            if self.tenCountsLb2 then
                self.tenCountsLb2:setString(getlocal("dailyTenCounts",{coutNums2}))
            end
        end
    end
    self:awardConditions()
end

function heroRecruitDialog:dispose()
    self.expandIdx=nil
    self.recruitItem1=nil
    self.recruitItem2=nil
    self.recruitItem3=nil
    self.leftTimeLb1=nil
    self.leftTimeLb2=nil
    self=nil

end




