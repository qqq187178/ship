--require "luascript/script/componet/commonDialog"
require "luascript/script/game/scene/scene/allianceFubenScene"
allianceFuDialog=commonDialog:new()

function allianceFuDialog:new(tabType,layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.rewardWidget=nil
    self.ownNumLb=nil
    self.availableNumLb=nil
    self.chapterCount=0
    self.rewardShow=false
    return nc
end

--设置或修改每个Tab页签
function allianceFuDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end    
    
end

        
--设置对话框里的tableView
function allianceFuDialog:initTableView()
    self.chapterCount=SizeOfTable(allianceFubenVoApi:getChapterCfg())
    local baseCount=allianceFubenVoApi:getBaseChapterNum()
    if self.chapterCount==baseCount and base.fbboss==1 then
        self.chapterCount=self.chapterCount+1
    end
    local function refreshFuben()
        if self and self.tv then
            self:doUserHandler()
            self.tv:reloadData()
        else
            self:initTableView2()
        end
    end
    if allianceFubenVoApi:getFlag(1)==-1 then
        local function achallengeGetHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if base.fbboss==1 then
                    local function allianceBossGetHandler(fn,bossdata)
                        local cret,cData=base:checkServerData(bossdata)
                        if cret==true then
                            refreshFuben()
                            allianceFubenVoApi:setFlag(1,1)
                        end   
                    end
                    socketHelper:allianceBossGet(allianceBossGetHandler)
                else
                    refreshFuben()
                    allianceFubenVoApi:setFlag(1,1)
                end
            end
        end
        socketHelper:achallengeGet(achallengeGetHandler)
    else
        refreshFuben()
    end
end

--设置对话框里的tableView
function allianceFuDialog:initTableView2()
    if self.bgLayer==nil then
        do return end
    end
    local function callBack4(...)
       return self:eventHandler4(...)
    end
    local hd4= LuaEventHandler:createHandler(callBack4)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd4,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSize.height-350),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(35,135))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    local rect = CCRect(0, 0, 50, 50)
    -- local capInSet = CCRect(60, 20, 1, 1)
    local capInSet = CCRect(20, 20, 10, 10)
    local function touch(hd,fn,idx)

    end
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",capInSet,touch)
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",capInSet,touch)
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",capInSet,touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 120))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    backSprie:setPosition(ccp(30,self.bgLayer:getContentSize().height-214))
    self.bgLayer:addChild(backSprie)

    local fubenVo=allianceFubenVoApi:getFuben()
    local attackCount=fubenVo.attackCount or 0

    local attackMaxNum=allianceFubenVoApi:getDailyAttackNum()
    self.attackNumLb=GetTTFLabel(getlocal("alliance_fuben_attack_num",{attackCount,attackMaxNum}),G_t4)
    self.attackNumLb:setAnchorPoint(ccp(0,0.5))
    self.attackNumLb:setPosition(10,backSprie:getContentSize().height/2+15)
    backSprie:addChild(self.attackNumLb,1)

    local descLb=GetTTFLabelWrap(getlocal("alliance_fuben_desc"),G_t6,CCSizeMake(self.bgLayer:getContentSize().width-140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(10,backSprie:getContentSize().height/2-20)
    backSprie:addChild(descLb,1)
    -- descLb:setColor(G_ColorYellowPro)

    local function tipTouch()
        local sd=smallDialog:new()
        local str1 = getlocal("alliance_fuben_tip_1")
        local str2 = getlocal("alliance_fuben_tip_2")
        local str3 = getlocal("alliance_fuben_tip_3")
        local str4 = getlocal("alliance_fuben_tip_4")
        local str5 = getlocal("alliance_fuben_tip_5")
        local str6 = getlocal("alliance_fuben_tip_6") -- 军团boss介绍
        local str7 = getlocal("alliance_fuben_tip_7")
        local tabStr = {" ",str7," ",str6," ",str5," ",str4," ",str3," ",str2," ",str1," "}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil})
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setPosition(ccp(backSprie:getContentSize().width-tipItem:getContentSize().width/2-20,backSprie:getContentSize().height/2))
    tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:addChild(tipMenu,1)

    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,self.bgLayer:getContentSize().height-220))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,130))

    self:initGetAllRewardsView()
end

function allianceFuDialog:eventHandler4(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.chapterCount
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-70,140)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local fubenVo=allianceFubenVoApi:getFuben()
        local isBossFu=allianceFubenVoApi:isBossFuben(idx+1)
        local chapterCfg=allianceFubenVoApi:getChapterCfg()
        local unlockId=fubenVo.unlockId or 1
        local playerLv=playerVoApi:getPlayerLevel()
        local limitLv=0
        local chapter
        local unlock=false
        local preComplete=true --当前章节的前一个章节是否完成
        local killNum=0
        local maxKillStr=""
        local awardNum=0
        local maxAwardStr=""
        local unlockStr
        if isBossFu==true then
            limitLv=allianceFubenVoApi:getBossFubenLimitLv()
            chapter=allianceFubenVoApi:getBossChapterCfg()
            unlock=allianceFubenVoApi:isBossFubenUnlock()
            local baseCount=allianceFubenVoApi:getBaseFubenNum()
            if unlockId>=tonumber(baseCount+1) then
                preComplete=true
            else
                preComplete=false
            end
            if playerLv<tonumber(limitLv) then
                unlock=false
            end
            killNum=allianceFubenVoApi:getAllianceBossKillCount()
            awardNum=allianceFubenVoApi:getbcount()
            maxKillStr=getlocal("infinity")
            maxAwardStr=getlocal("infinity")
        else
            limitLv=allianceFubenVoApi:getBaseFubenLimitLv(tonumber(idx+1))
            chapter=chapterCfg[idx+1]
            local unlockChapterId=math.ceil(unlockId/chapter.maxNum)
            if tonumber(idx+1)>1 then
                if idx<unlockChapterId and unlockId>=tonumber(idx)*tonumber(chapter.maxNum) then
                    preComplete=true
                else
                    preComplete=false
                end
            end
            if tonumber(idx+1)<=unlockChapterId and playerLv>=tonumber(limitLv) then
                unlock=true
            end
            local killNumTab=fubenVo.killCount or {}
            local awardNumTab=fubenVo.rewardCount or {}

            if killNumTab and SizeOfTable(killNumTab)>0 then
                for k,v in pairs(killNumTab) do
                    if tonumber(v) and tonumber(v)>(((idx+1)-1)*chapter.maxNum) and tonumber(v)<=((idx+1)*chapter.maxNum) then
                        killNum=killNum+1
                    end
                end
            end
            if awardNumTab and SizeOfTable(awardNumTab)>0 then
                for k,v in pairs(awardNumTab) do
                    if tonumber(v) and tonumber(v)>(((idx+1)-1)*chapter.maxNum) and tonumber(v)<=((idx+1)*chapter.maxNum) then
                        awardNum=awardNum+1
                    end
                end
            end
            maxKillStr=tostring(chapter.maxNum)
            maxAwardStr=tostring(chapter.awardMaxNum)
        end
  
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(hd,fn,idx)
        end
        -- local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",capInSet,cellClick)    
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70, 135))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0))
        backSprie:setTag(idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-70)/2,5))
        cell:addChild(backSprie,1)


        local fubenSp=CCSprite:createWithSpriteFrameName(chapter.icon)
        fubenSp:setAnchorPoint(ccp(0.5,0.5))
        local scale=1
        fubenSp:setScaleX(scale)
        fubenSp:setPosition(ccp(10+fubenSp:getContentSize().width/2*scale,fubenSp:getContentSize().height/2+10))
        backSprie:addChild(fubenSp,1)

        local fbSize=28
        if G_isLongLanguage()==true then
            fbSize=22
        end

        local nameLb=GetTTFLabel(getlocal(chapter.name),G_t4)
        nameLb:setAnchorPoint(ccp(0.5,0))
       -- nameLb:setPosition(ccp(10+fubenSp:getContentSize().width/2*scale,backSprie:getContentSize().height-10))
        nameLb:setPosition(ccp(fubenSp:getContentSize().width/2,fubenSp:getContentSize().height))
        fubenSp:addChild(nameLb,1)
        -- nameLb:setColor(G_ColorGreen)

        if preComplete==false then
            unlockStr=getlocal("alliance_unlock_str1")
        elseif playerLv<tonumber(limitLv) then
            unlockStr=getlocal("alliance_unlock_str2",{limitLv})
        end
        if unlock==false then
            local function touchLuaSpr()
             
            end

            fubenSp:setColor(ccc3(80,80,80))
            nameLb:setColor(G_ColorGray)
            
            local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
            lockSp:setAnchorPoint(CCPointMake(0.5,0.5))
            lockSp:setPosition(ccp(10+fubenSp:getContentSize().width/2*scale,backSprie:getContentSize().height/2))
            local lockScale=0.8
            lockSp:setScaleX(lockScale*1/scale)
            lockSp:setScaleY(lockScale)
            backSprie:addChild(lockSp,2)

            if unlockStr then
                local unlockLb=GetTTFLabelWrap(unlockStr,G_getLS(G_t12,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                unlockLb:setAnchorPoint(ccp(1,0.5))
                unlockLb:setColor(G_ColorRed)
                unlockLb:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2+35))
                backSprie:addChild(unlockLb,1)
                -- unlockLb:setColor(G_ColorRed)
            end
        end

        local star=chapter.star
        local starNum=math.ceil(star)
        local starSize=26
        local spaceWidth=28
        for i=1,starNum do
            local cStar
            local starScale=1
            if i==starNum and ((star*2)%2)>0 then
                -- cStar=CCSprite:createWithSpriteFrameName("starIconEmpty.png")
                cStar=CCSprite:createWithSpriteFrameName("gameoverstar_black.png")
                starScale=starSize/cStar:getContentSize().width
            else
                cStar=CCSprite:createWithSpriteFrameName("StarIcon.png")
                -- cStar=CCSprite:createWithSpriteFrameName("gameoverstar_gray.png")
                starScale=starSize/cStar:getContentSize().width
            end
            cStar:setAnchorPoint(ccp(0.5,0.5))
            cStar:setScale(starScale)

            local firstX=(fubenSp:getContentSize().width*scale-(spaceWidth*starNum))/2
            cStar:setPosition(ccp(firstX+starSize/2+spaceWidth*(i-1),fubenSp:getContentSize().height/2*scale))
            -- cStar:setPosition(ccp(30+fubenSp:getContentSize().width*scale+difficultyLb:getContentSize().width+spaceWidth*(i-1),68))
            -- backSprie:addChild(cStar,1)
            fubenSp:addChild(cStar,1)
        end
      
        local killNumLb=GetTTFLabel(getlocal("alliance_fuben_kill",{killNum,maxKillStr}),G_t11)
        killNumLb:setAnchorPoint(ccp(0,0))
        killNumLb:setPosition(ccp(20+fubenSp:getContentSize().width*scale,60))
        backSprie:addChild(killNumLb,1)

        local awardNumLb=GetTTFLabel(getlocal("alliance_fuben_award",{awardNum,maxAwardStr}),G_t11)
        awardNumLb:setAnchorPoint(ccp(0,0))
        awardNumLb:setPosition(ccp(20+fubenSp:getContentSize().width*scale,20))
        backSprie:addChild(awardNumLb,1)

        -- local awardNumLb=GetTTFLabel(getlocal("scheduleChapter",{0,chapter.awardMaxNum}),25)
        -- awardNumLb:setAnchorPoint(ccp(0.5,1))
        -- awardNumLb:setPosition(ccp(backSprie:getContentSize().width-75,backSprie:getContentSize().height-50))
        -- backSprie:addChild(awardNumLb,1)

        local function enterFubenHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                
                local chapterId=tag
                local isBossFu=allianceFubenVoApi:isBossFuben(chapterId)
                local playerLv=playerVoApi:getPlayerLevel()
                local baseLimit=allianceFubenVoApi:getBaseFubenLimitLv(tag) --普通副本限制等级
                local bossLimit=allianceFubenVoApi:getBossFubenLimitLv() --boss副本限制等级
                if playerLv<baseLimit and tag>1 and isBossFu==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_fuben_lvlimit",{baseLimit}),30)
                    do return end
                elseif playerLv<bossLimit and tag>1 and isBossFu==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_fuben_lvlimit",{bossLimit}),30)
                    do return end
                end

                local isCall=false
                if isBossFu==true then
                    allianceFubenScene:setShow(self.layerNum+1,chapterId)
                else
                    local fubenVo1=allianceFubenVoApi:getFuben()
                    local unlockId1=fubenVo1.unlockId or 1
                    local unlockChapterId1=math.ceil(unlockId1/chapter.maxNum)
                    local minsid=(chapterId-1)*chapter.maxNum+1
                    local maxsid=chapterId*chapter.maxNum
                    for i=minsid,maxsid do
                        if fubenVo1.tank==nil or (fubenVo1.tank~=nil and fubenVo1.tank[i]==nil) then
                            isCall=true
                        end
                    end
                    if idx+1<=unlockChapterId1 then
                        -- if allianceFubenVoApi:getFlag(3)<=0 then
                        if isCall==true then
                            local function achallengeListCallback(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    -- allianceFubenVoApi:setFlag(3,1)
                                    allianceFubenScene:setShow(self.layerNum+1,chapterId)
                                end
                            end
                            socketHelper:achallengeList(minsid,maxsid,achallengeListCallback)
                        else
                            allianceFubenScene:setShow(self.layerNum+1,chapterId)
                        end
                    end
                end
            end
        end
        local viewItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",enterFubenHandler,idx+1,getlocal("alliance_list_check_info"),25)
        local btnScale=0.8
        viewItem:setScale(btnScale)
        local viewMenu=CCMenu:createWithItem(viewItem)
        viewMenu:setAnchorPoint(ccp(0.5,0.5))
        viewMenu:setPosition(ccp(backSprie:getContentSize().width-viewItem:getContentSize().width/2*btnScale-10,viewItem:getContentSize().height/2*btnScale+20))
        viewMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(viewMenu,2)

        if unlock==false then
            viewItem:setEnabled(false)
        end

        return cell

    elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
    elseif fn=="ccTouchMoved" then
           self.isMoved=true
    elseif fn=="ccTouchEnded"  then
           
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end

--点击tab页签 idx:索引
function allianceFuDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
         else
            v:setEnabled(true)
         end
    end
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function allianceFuDialog:doUserHandler()
    if G_isNull(self.attackNumLb) == false then
        local attackMaxNum=allianceFubenVoApi:getDailyAttackNum()
        local fubenVo=allianceFubenVoApi:getFuben()
        self.attackNumLb:setString(getlocal("alliance_fuben_attack_num",{fubenVo.attackCount,attackMaxNum}))
    end
end

function allianceFuDialog:initGetAllRewardsView()
    if base.fubenOneKeySwitch~=1 then
        do return end
    end
    -- 一键领取按钮是否可用
    local showRewardMenu = allianceFubenVoApi:getAllFubenCanReward()
    -- 一件领取所有副本奖励
    if self.bgLayer:getChildByTag(1091)==nil then
        local function getAllRewardFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function sendRewardAllFunc(expendFlag,bossBoxNum)
                local function rewardCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        local reward=sData.data.reward
                        local rewardTab=FormatItem(reward)
                        -- 添加奖励
                        for k,v in pairs(rewardTab) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                        end
                        -- 显示奖励
                        G_showRewardTip(rewardTab)
                        -- 领奖副本数
                        local acrdCount = 0
                        -- 设置已领取副本
                        if sData.data.bids~=nil then
                            for k,v in pairs(sData.data.bids) do
                                print("setRewardCount",v)
                                allianceFubenVoApi:setRewardCount(v)
                                acrdCount = acrdCount + 1
                            end
                        end
                        if bossBoxNum and bossBoxNum>0 then
                            -- 设置已领取的boss宝箱个数
                            allianceFubenVoApi:setBossRewardCount(bossBoxNum)
                        end
                        -- 设置已使用捐献
                        if sData.data.use_rais~=nil then
                            local costDonate = tonumber(sData.data.use_rais)
                            local uid = playerVoApi:getUid()
                            allianceMemberVoApi:setUseDonate(uid,costDonate)
                        end
                        -- 更新领奖数量
                        if acHeartOfIronVoApi then
                            acHeartOfIronVoApi:updateNum("acrd",acrdCount)
                        end
                        -- 刷新按钮
                        self:initGetAllRewardsView()
						if self.tv then
                        	self.tv:reloadData()
						end
                    end
                end
                socketHelper:achallengeGetRewardAll(playerVoApi:getUid(),expendFlag,rewardCallBack,bossBoxNum)
            end
            -- 需要消耗的贡献  allianceBossBoxNum=可领取的军团boss宝箱
            local canReward,costDonate,hasFree,allianceBossBoxNum = allianceFubenVoApi:getAllFubenCanReward()
            -- 不可领取刷新按钮
            if canReward==false then
                self:initGetAllRewardsView()
                do return end
            end
            -- 点击消耗
            local function sureFunc()
                sendRewardAllFunc(1,allianceBossBoxNum)
            end
            -- 不消耗，免费领
            local function CancleFunc()
                if hasFree~=true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_fuben_reward_free_prompt"),30)
                    do return end
                end
                sendRewardAllFunc()
            end
            if costDonate>0 then
                self.fubenRewardSd=smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),CancleFunc,getlocal("dialog_title_prompt"),getlocal("alliance_fuben_reward_need",{costDonate}),nil,self.layerNum+1,nil,nil,sureFunc,getlocal("daily_lotto_tip_2"),getlocal("activity_tankjianianhua_Consume"))
                if self.fubenRewardSd~=nil then
                    G_AllianceDialogTb["fubenRewardSd"]=self.fubenRewardSd
                end
            else
                CancleFunc()
            end
        end

        local function raidHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local attackMaxNum=allianceFubenVoApi:getDailyAttackNum()
            local fubenVo=allianceFubenVoApi:getFuben()

            if fubenVo.attackCount >= attackMaxNum then
                G_showTipsDialog(getlocal("backstage8039"))
                do return end
            end

            local function raidCallBack(flag)
                if flag then
                    G_showTipsDialog(getlocal("super_weapon_challenge_raid_complete"))
                    -- 刷新按钮
                    self:initGetAllRewardsView()
                    self:doUserHandler()
                    if self.tv then
                        self.tv:reloadData()
                    end
                end
            end
            require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
            local td = tankStoryDialog:new(nil,nil,nil,nil,nil,nil,nil,raidCallBack,{allianceFubenRaid=true})
            if td then
                local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
                sceneGame:addChild(dialog,7)
            end
        end

        local raidItem = GetButtonItem("newUI_btn7.png","newUI_btn7.png","newUI_btn7.png",raidHandler,12,getlocal("elite_challenge_raid_btn"),24)
        raidItem:setPosition(self.bgLayer:getContentSize().width/2-150,70)
        local getAllRewardItem = GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",getAllRewardFunc,11,getlocal("activity_shareHappiness_getAll"),24)
        getAllRewardItem:setPosition(self.bgLayer:getContentSize().width/2+150,70)
        local clickItemBtn=CCMenu:createWithItem(getAllRewardItem)
        clickItemBtn:addChild(raidItem)
        clickItemBtn:setAnchorPoint(ccp(0.5,0))
        clickItemBtn:setPosition(ccp(0,0))
        clickItemBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        clickItemBtn:setTag(1091)
        self.bgLayer:addChild(clickItemBtn,1)
        -- 设置全部获取是否可点击
        getAllRewardItem:setEnabled(showRewardMenu)
    else
        local rewardMenu = tolua.cast(self.bgLayer:getChildByTag(1091),"CCMenu")
        if rewardMenu~=nil then
            local rewardItem = tolua.cast(rewardMenu:getChildByTag(11),"CCMenuItemSprite")
            if rewardItem~=nil then
                rewardItem:setEnabled(showRewardMenu)
            end
        end
    end
end

function allianceFuDialog:showRewardWidget()
    -- if self.rewardWidget then
    --     self:resetTv(false)
    --     self.rewardWidget:setVisible(true)
    --     local moveTo=CCMoveTo:create(1,CCPointMake(G_VisibleSize.width/2,20))
    --     self.rewardWidget:runAction(moveTo)
    --     self.rewardShow=true
    -- end
end

function allianceFuDialog:hideRewardWidget()
    -- if self.rewardWidget then
    --     self:resetTv(true)
    --     self.rewardWidget:setVisible(true)
    --     local moveTo=CCMoveTo:create(1,CCPointMake(G_VisibleSize.width/2,-3*self.rewardWidget:getContentSize().height))
    --     self.rewardWidget:runAction(moveTo)
    --     self.rewardShow=false
    -- end
end

function allianceFuDialog:resetTv(isExpand)
    -- local tvHeight=G_VisibleSize.height-250
    -- local tvPosY=40
    -- if isExpand==false then
    --     tvHeight=G_VisibleSize.height-330
    --     tvPosY=110
    -- end
    -- self.tv:removeFromParentAndCleanup(true)
    -- self.tv=nil
    -- local function callBack4(...)
    --    return self:eventHandler4(...)
    -- end
    -- local hd4= LuaEventHandler:createHandler(callBack4)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd4,CCSizeMake(self.bgLayer:getContentSize().width-50,tvHeight),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(35,tvPosY))
    -- self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(120)
end

function allianceFuDialog:refreshRewardWidget()
    -- local ownNum,availableNum,costDonate,fubenIdTb,bcount=allianceFubenVoApi:getFunbenRewards()
    -- if self.ownNumLb and self.availableNumLb then
    --     self.ownNumLb:setString(getlocal("alliance_own_rewards",{ownNum}))
    --     self.availableNumLb:setString(getlocal("alliance_rewards_available",{availableNum}))
    -- end
    -- if tonumber(ownNum)>0 then
    --     if self.rewardShow==false then
    --         self:showRewardWidget()
    --     end
    -- else
    --     if self.rewardShow==true then
    --         self:hideRewardWidget()
    --     end
    -- end
end

--点击了cell或cell上某个按钮
function allianceFuDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function allianceFuDialog:tick()
    
    if self and self.tv then
        local refreshFlag=allianceFubenVoApi:isRefreshData()
        if allianceFubenVoApi:getFlag(1)==0 or refreshFlag==true then
            self:doUserHandler()
            self.tv:reloadData()
            allianceFubenVoApi:setFlag(1,1)
            if refreshFlag==true then
                local function achallengeGetHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        local function allianceBossGetHandler(fn,bossdata)
                            local cret,cData=base:checkServerData(bossdata)
                            if cret==true then
                                if self and self.tv then
                                    self:doUserHandler()
                                    self.tv:reloadData()
                                end
                                local data={changeType=2}
                                eventDispatcher:dispatchEvent("allianceBossFuben.damageChanged",data)
                            end
                        end
                        socketHelper:allianceBossGet(allianceBossGetHandler)
                    end
                end
                socketHelper:achallengeGet(achallengeGetHandler)
            end
            self:initGetAllRewardsView()
        end
    end   
end

function allianceFuDialog:regetAllianceBoss()
    local function allianceBossGetHandler(fn,bossdata)
        local cret,cData=base:checkServerData(bossdata)
        if cret==true then
            if self and self.tv then
                self:doUserHandler()
                self.tv:reloadData()
            end
            local data={changeType=2}
            eventDispatcher:dispatchEvent("allianceBossFuben.damageChanged",data)
        end   
    end
    socketHelper:allianceBossGet(allianceBossGetHandler)
end

function allianceFuDialog:dispose()
    local data={key="alliance_duplicate"}
    eventDispatcher:dispatchEvent("allianceFunction.numChanged",data)
    self.expandIdx=nil
    self.rewardWidget=nil
    self.ownNumLb=nil
    self.availableNumLb=nil
    self.chapterCount=0
    self.rewardShow=false
    self=nil
end




