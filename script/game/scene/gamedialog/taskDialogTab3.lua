taskDialogTab3={} -- 普通任务页签

function taskDialogTab3:new(parentDialog)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=nil
    self.parentDialog = parentDialog

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionIcon.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/taskTab3Img.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    require "luascript/script/config/gameconfig/expeditionCfg"
    require "luascript/script/config/gameconfig/superEquipCfg"
    require "luascript/script/game/scene/gamedialog/CCListView"
    require "luascript/script/config/gameconfig/eliteChallengeCfg"
    require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
    return nc
end

function taskDialogTab3:init(layerNum,parentLayer,info)
    self.layerNum=layerNum
    self.parentLayer=parentLayer
    self.bgLayer=CCLayer:create()

    self.info=info
    self.showArroWTb={false,false,false,false}
    self:initTableView()
    return self.bgLayer
end

function taskDialogTab3:initTableView()
    self.cellH=150
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-200),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function taskDialogTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local cellNum = 8
    if medalVoApi:isOpenMedal() == 1 then
        cellNum = cellNum + 1
    end
    return cellNum
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH+5)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local bkgH=self.cellH
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,bkgH))
    backSprie:setPosition(ccp(30,0))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local bkgW=backSprie:getContentSize().width
    local iconTb={"arenaIcon.png", "expeditionIcon.png", "taskTab3_hbfz.png", "taskTab3_cjzb.png", "recruitIconNew.png", "icon_supply_lines.png", "taskTab3_fb.png", "taskTab3_zbts.png","taskTab3_zbts.png"}
    local iconSp = CCSprite:createWithSpriteFrameName(iconTb[idx+1])
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(ccp(20,bkgH*0.5))
    backSprie:addChild(iconSp)

    local nameTb={"arena_title","expedition","armorMatrix","superEquip_title","task_tab3_jlzm_lab1","accessory_title_2","task_tab3_fb_lab1","task_tab3_zbts_lab1","medal_gotoGet"}
    local nameLb = GetTTFLabelWrap(getlocal(nameTb[idx+1]),G_getLS(G_t4,20),CCSizeMake(210,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width+15,bkgH*0.5))
    backSprie:addChild(nameLb)

    -- local initFunTb={self.add_jsyx, self.add_bjx, self.add_yzj, self.add_fb, self.add_jtfb, self.add_jlzm, self.add_zbts, self.add_cjwq, self.add_hbfz}
    -- local callFun=initFunTb[idx+1]
    -- local isOpen=callFun(backSprie, self.layerNum)
    local isOpen=false
    if idx==0 then
        isOpen=self:add_jsyx(backSprie,bkgW,bkgH)
    elseif idx==1 then
        isOpen=self:add_yzj(backSprie,bkgW,bkgH)
    elseif idx==2 then
        isOpen=self:add_hbfz(backSprie,bkgW,bkgH)
    elseif idx==3 then
        isOpen=self:add_cjwq(backSprie,bkgW,bkgH)
    elseif idx==4 then
        isOpen=self:add_jlzm(backSprie,bkgW,bkgH)
    elseif idx==5 then
        isOpen=self:add_bjx(backSprie,bkgW,bkgH)
    elseif idx==6 then
        isOpen=self:add_fb(backSprie,bkgW,bkgH)
    elseif idx==7 then
        isOpen=self:add_zbts(backSprie,bkgW,bkgH)
    elseif idx==8 then
        isOpen=self:add_hzxt(backSprie,bkgW,bkgH)
    end

    if isOpen==true then
        cell:addChild(backSprie)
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

--军事演习
function taskDialogTab3:add_jsyx(bkg,bkgW,bkgH)
    if base.ifMilitaryOpen~=1 then
      return false
    end

    local curNum=self.info.userarena.attack_count--已经使用次数
    local maxNum=self.info.userarena.attack_num--最大次数
    local hasBuy=self:isCanBuyChallengeTimes()--是否还能购买次数
    local lastTime=self.info.userarena.cdtime_at-base.serverTime--等待时间
    local canUseNum=maxNum-curNum--当前可用次数

    local stateStr=""
    local btnStr=""
    local stateNum=1
    local lbColor=G_ColorRed
    if canUseNum>0 then
        if lastTime>0 then
            stateNum=4
            stateStr=getlocal("task_tab3_jsyx_lab2")--倒计时未结束
            btnStr="accelerateBuild"--加速
        else
            local isEableAttack=true
            local num=0;
            for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
                if SizeOfTable(v)==0 then
                    num=num+1;
                end
            end
            if num==6 then
                isEableAttack=false
            end
            if isEableAttack==false then
                stateNum=1
                stateStr=getlocal("task_tab3_fb_lab14")--未设置部队
                btnStr="ac_lighttower_tab1_btn2"
            else
                stateNum=3
                stateStr=""
                btnStr="elite_challenge_raid_btn"--扫荡
                stateStr=getlocal("elite_battle_count",{canUseNum})
                lbColor=G_ColorWhite
            end
        end
    else
        if hasBuy==true then
            stateNum=2
            stateStr=getlocal("task_tab3_jsyx_lab1")--次数已经用完，购买
            btnStr="buy"
        else
            stateNum=1
            stateStr=getlocal("fleet_go_no_time")--今日次数已用尽
            btnStr="ac_lighttower_tab1_btn2"
        end
    end

    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setColor(lbColor)
    stateLb:setPosition(ccp(bkgW-100,bkgH-35))
    bkg:addChild(stateLb)

    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if stateNum==1 then
                G_goToDialog("mb",self.layerNum+1,true)
            elseif stateNum==2 then
                self:buyChangeNum()
            elseif stateNum==3 then
                self:jsyxSD()
            elseif stateNum==4 then
                self:jsyxJS()
            end
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal(btnStr),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    menu:setPosition(ccp(bkgW-20,10))

    return true
end

--远征军
function taskDialogTab3:add_yzj(bkg,bkgW,bkgH)
    if playerVoApi:getPlayerLevel()<25 or base.ea~=1 then
      return false
    end

    local canUseNum=1--当前可用次数

    local stateStr=""
    local btnStr="elite_challenge_raid_btn"
    local stateNum=1
    local stateNum=1
    local lbColor=G_ColorRed
    self.expedition=self.info.expedition

    local isCan,canNum=self:isShowNewRaidBtn()
    if isCan then
        stateNum=1
        stateStr=getlocal("expeditionRaidDesc",{canNum})--扫荡
        lbColor=G_ColorWhite
    else
        if self:getLeftNum()<1 then
            stateNum=2
            stateStr=getlocal("task_tab3_jsyx_lab1")--次数已用完
            btnStr="ac_lighttower_tab1_btn2"
        else
            if self:isAllReward()==false then
                --先去领奖
                stateNum=2
                stateStr=getlocal("task_tab3_gqsd_lab2")
                btnStr="ac_lighttower_tab1_btn2"
            else
                stateNum=4
                stateStr=""
                btnStr="signAgainBtn"--重新开始
            end
        end
    end

    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setColor(lbColor)
    stateLb:setPosition(ccp(bkgW-100,bkgH-35))
    bkg:addChild(stateLb)

    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if stateNum==1 then
                self:yzjSD()
            elseif stateNum==2 then
                G_goToDialog("eb",self.layerNum+1,true)
            elseif stateNum==4 then
                local isWin=self.expedition.info.win
                if isWin==nil or isWin==false then
                    local function sureFun()
                        self:signAgainBtn()
                    end
                    local function gotoFun()
                        G_goToDialog("eb",self.layerNum+1,true)
                    end
                    smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("task_tab3_fb_lab13"),"",nil,self.layerNum+1,nil,nil,gotoFun,getlocal("signAgainBtn"),getlocal("activity_heartOfIron_goto"),true)
                else
                    self:signAgainBtn()
                end
            end
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal(btnStr),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    menu:setPosition(ccp(bkgW-20,10))

    return true
end

--海兵方阵
function taskDialogTab3:add_hbfz(bkg,bkgW,bkgH)
    if base.armor~=1 or playerVoApi:getPlayerLevel()<armorCfg.openLvLimit then
        return false
    end

    armorMatrixVoApi:setArmorMatrixInfo(self.info.armor)

    local ln1=self.info.armor.free[1][2]--低级剩余免费次数
    local ln2=self.info.armor.free[2][2]--高级剩余免费次数

    local maxN1=armorCfg.maxFreeNum1
    local maxN2=armorCfg.maxFreeNum2

    local curN1=maxN1-ln1
    local curN2=maxN2-ln2

    local stateNum=1
    local btnStr=getlocal("recruit")
    if base.harmonyversion == 1 then
        btnStr=getlocal("task_tab3_fb_lab15")
    end

    if ln1<1 and ln2<1 then
        btnStr=getlocal("ac_lighttower_tab1_btn2")
        stateNum=2
    end

    local stateLb1=GetTTFLabel(getlocal("task_tab3_hjfz_lab1",{maxN1-curN1,maxN1}),G_getLS(20,18))
    stateLb1:setAnchorPoint(ccp(1,0.5))
    stateLb1:setPosition(ccp(bkgW-45,bkgH-20))
    bkg:addChild(stateLb1)

    if curN1>=maxN1 then
        stateLb1:setColor(G_ColorRed)
    end

    local stateLb2=GetTTFLabel(getlocal("task_tab3_hjfz_lab2",{maxN2-curN2,maxN2}),G_getLS(20,18))
    stateLb2:setAnchorPoint(ccp(1,0.5))
    stateLb2:setPosition(ccp(bkgW-45,bkgH-50))
    bkg:addChild(stateLb2)

    if curN2>=maxN2 then
        stateLb2:setColor(G_ColorRed)
    end

    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then   
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData and sData.data then
                    local rewardP={}
                    if sData.data.report then
                        for k,v in pairs(sData.data.report) do
                            local rewardItem=FormatItem(v)
                            G_addPlayerAward(rewardItem[1].type,rewardItem[1].key,rewardItem[1].id,rewardItem[1].num)
                            table.insert(rewardP,rewardItem[1])
                        end
                    end

                    --大陆审核添加奖励
                    if sData.data.hReward then
                        local haward = sData.data.hReward
                        if base.harmonyversion == 1 and haward and haward[1] then
                            local hawardf = FormatItem(haward[1])
                            local hitem = hawardf[1]
                            G_addPlayerAward(hitem.type,hitem.key,hitem.id,hitem.num)
                        end
                    end
                    self:hbfz_showReward(rewardP,self.layerNum+1,"armor")
                end
            end
            if stateNum==1 then
                local isOver,leftNum=armorMatrixVoApi:bagIsOver(1)
                if isOver then
                    local function gotoFun()
                        G_goToDialog2("armorMatrix",self.layerNum+1,true)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("task_tab3_fb_lab12"),nil,self.layerNum+1,nil,nil,gotoFun,getlocal("cancel"),getlocal("activity_heartOfIron_goto"))
                    return
                end
                socketHelper:user_armorlottery(realSwitchSubTab)
            else
                G_goToDialog2("armorMatrix",self.layerNum+1,true)
            end
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,btnStr,25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    menu:setPosition(ccp(bkgW-20,10))
    return true
end

--超级武器
function taskDialogTab3:add_cjwq(bkg,bkgW,bkgH)
    if playerVoApi:getPlayerLevel()<superEquipCfg.equipOpenLevel then
        return false
    end

    superEquipVoApi:initData(self.info.sequip)
    local stateNum=1
    local stateStr=""
    local btnStr=""
    lbColor=G_ColorWhite
    if superEquipVoApi:getEquipCost(1,1)==0 then
        btnStr="task_tab3_cjzb_lab1"
        if base.harmonyversion == 1 then
            btnStr="task_tab3_fb_lab15"
        end
        stateStr=getlocal("task_tab3_fb_lab16",{1,1})
    else
        stateNum=2
        stateStr=getlocal("task_tab3_jsyx_lab1")--次数已用完
        btnStr="ac_lighttower_tab1_btn2"
        lbColor=G_ColorRed
    end

    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setPosition(ccp(bkgW-100,bkgH-35))
    stateLb:setColor(lbColor)
    bkg:addChild(stateLb)

    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData and sData.data and sData.data.reward then
                    local rewardP=FormatItem(sData.data.reward)
                    G_dayin(rewardP)

                    if base.harmonyversion == 1 and sData.data.hReward then
                        local hReward = FormatItem(sData.data.hReward[1])[1]
                        G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
                    end

                    self:hbfz_showReward(rewardP, self.layerNum+1, "sequip")
                end
            end
            if stateNum==1 then
                socketHelper:superEquipGet("gold",1,realSwitchSubTab)
            elseif stateNum==2 then
                G_goToDialog("fb",self.layerNum+1,true)
            end
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal(btnStr),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    menu:setPosition(ccp(bkgW-20,10))

    return true
end

--将领招募
function taskDialogTab3:add_jlzm(bkg,bkgW,bkgH)
    heroVoApi:init(self.info.hero)
    
    local isFree,freeNum = heroVoApi:isHasFreeLottery()

    local stateNum=1
    local btnStr="recruit"
    if base.harmonyversion == 1 then
        btnStr="task_tab3_fb_lab15"
    end

    if isFree==false then
        btnStr="ac_lighttower_tab1_btn2"
        stateNum=2
    end

    local stateLb1=GetTTFLabel(getlocal("task_tab3_hjfz_lab1",{freeNum, heroCfg.payTicketLimit}),G_getLS(20,18))
    stateLb1:setAnchorPoint(ccp(1,0.5))
    stateLb1:setPosition(ccp(bkgW-45,bkgH-40))
    bkg:addChild(stateLb1)

    if isFree==false then
        stateLb1:setColor(G_ColorRed)
    end

    local function clkHandler(tag,object)
        local function callback3(fn,data)
            local oldHeroList3=heroVoApi:getHeroList()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.reward then
                    local content={}
                    local msgContent={}
                    local report=sData.data.reward or {}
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
                        local awardTb=FormatItem(v) or {}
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
                self:updataUI()
            end
        end
        if stateNum==1 then
            socketHelper:user_herolottery(callback3)
        else
            G_goToDialog("jz",self.layerNum+1,true)
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal(btnStr),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    menu:setPosition(ccp(bkgW-20,10))

    return true
end

--补给线
function taskDialogTab3:add_bjx(bkg,bkgW,bkgH)
    if playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv then
        return false
    end

    if self.info.echallenge and self.info.accessory then
        accessoryVoApi:onRefreshData(self.info.accessory)
        accessoryVoApi:formatECData(self.info.echallenge)
        accessoryVoApi:setFlag(1)
    else
        return false
    end

    local stateLb=""
    local btnStr=""
    --是否能扫荡关卡 0：可以，1：vip等级不够，2：没有剩余的3星关卡，3：仓库不足，4：能量不足
    local stateNum,needVipLevel=accessoryVoApi:canRaid()
    if stateNum==0 then
        stateStr=""
        btnStr="elite_challenge_raid_btn"
    elseif stateNum==1 then
        stateStr=getlocal("task_tab3_fb_lab11",{needVipLevel})
        btnStr="recharge"
    elseif stateNum==2 then
        stateStr=getlocal("task_tab3_bjx_lab1")
        btnStr="ac_lighttower_tab1_btn2"
    elseif stateNum==3 then
        stateStr=getlocal("task_tab3_bjx_lab2")
        btnStr="ac_lighttower_tab1_btn2"
    elseif stateNum==4 then
        stateStr=getlocal("backstage2001")
        btnStr="buy"
    end

    if stateNum==0 and self.showArroWTb[1]==true then
        self:addFightPanel(bkg,bkgW,bkgH)
    end

    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setColor(G_ColorRed)
    stateLb:setPosition(ccp(bkgW-90,bkgH-50))
    bkg:addChild(stateLb)

    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if stateNum==0 then
                self:addFightPanel(bkg,bkgW,bkgH)
            elseif stateNum==1 then
                vipVoApi:showRechargeDialog(self.layerNum+1)
            elseif stateNum==2 then
                G_goToDialog("ab",self.layerNum+1,true)
            elseif stateNum==3 then
                G_goToDialog("au",self.layerNum+1,true)
            elseif stateNum==4 then
                G_buyEnergy(self.layerNum+1)
            end
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal(btnStr),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0))
    btn:setScale(0.8)
    menu:setPosition(ccp(bkgW-20,10))


    local cfg=accessoryVoApi:getEChallengeCfg()
    local leftResetNum=accessoryVoApi:getLeftResetNum()
    local stateLb2=GetTTFLabelWrap(getlocal("arena_numLeft",{leftResetNum}),G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb2:setAnchorPoint(ccp(0.5,0.5))
    -- stateLb2:setColor(G_ColorRed)
    stateLb2:setPosition(ccp(bkgW-250,bkgH-50))
    bkg:addChild(stateLb2)

    local function clkHandler2(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local resetGemsTab=cfg.resetGems
            local usedResetNum=accessoryVoApi:getUsedResetNum()
            if usedResetNum>=accessoryVoApi:getResetMaxNum() then
                do return end
            end
            local resetGems=resetGemsTab[usedResetNum+1]
            if(activityVoApi:checkActivityEffective("accessoryFight"))then
                resetGems=resetGems*activityCfg.accessoryFight.serverreward.reducePrice
            end
            
            local needGem=resetGems-playerVoApi:getGems()
            if needGem>0 then
                GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,resetGems)
            else
                local remainNum=accessoryVoApi:getLeftResetNum()
                local function resetConfirm()
                    local function ecResetCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.ts then
                                playerVoApi:setValue("gems",playerVoApi:getGems()-resetGems)
                                accessoryVoApi:resetData(sData.ts)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_reset_success"),30)
                                self:updataUI()
                            end
                        end
                    end
                    socketHelper:echallengeReset(ecResetCallback)
                end
                if remainNum>0 then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetConfirm,getlocal("dialog_title_prompt"),getlocal("elite_challenge_reset_remind",{resetGems}),nil,self.layerNum+1)
                end
            end
        end
    end

    local btn2,menu2,lb2=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler2,getlocal("dailyTaskReset"),25,self.layerNum,bkg)
    btn2:setAnchorPoint(ccp(1,0))
    btn2:setScale(0.8)
    menu2:setPosition(ccp(bkgW-190,10))

    if leftResetNum>0 then
        btn2:setEnabled(true)
    else
        btn2:setEnabled(false)
    end

    return true
end

--副本
function taskDialogTab3:add_fb(bkg,bkgW,bkgH)
    if self.showArroWTb[2]==true then
        self:addFightPanel_fb(bkg,bkgW,bkgH)
    end
    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
           self:addFightPanel_fb(bkg,bkgW,bkgH)
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0.5))
    menu:setPosition(ccp(bkgW-20,bkgH*0.5))

    return true
end

--装备探索
function taskDialogTab3:add_zbts(bkg,bkgW,bkgH)
    if self.showArroWTb[3]==true then
        self:addFightPanel_zbts(bkg,bkgW,bkgH)
    end
    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
           self:addFightPanel_zbts(bkg,bkgW,bkgH)
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0.5))
    menu:setPosition(ccp(bkgW-20,bkgH*0.5))

    return true
end

--徽章系统
function taskDialogTab3:add_hzxt(bkg,bkgW,bkgH)
    if self.showArroWTb[4]==true then
        self:addFightPanel_hzxt(bkg,bkgW,bkgH)
    end
    local function clkHandler(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
           self:addFightPanel_hzxt(bkg,bkgW,bkgH)
        end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("medal_fuben_raid"),25,self.layerNum,bkg)
    btn:setAnchorPoint(ccp(1,0.5))
    menu:setPosition(ccp(bkgW-20,bkgH*0.5))

    return true
end

--公共部分
function taskDialogTab3:updataUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if sData and sData.data then
            self.info=sData.data
            self:refresh()
        end
    end
    socketHelper:user_funmerge(realSwitchSubTab)
end

function taskDialogTab3:refresh()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function taskDialogTab3:dispose()
	self.layerNum=nil
    self.info=nil
    self.tv=nil
end

function taskDialogTab3:tick()
    if self.isPlayAnim==true then
        if self.countDown and self.countDown>0 then
            self.countDown=self.countDown-1
            if self.progress then
                local maxSec=3
                local percent=(maxSec - self.countDown)/maxSec*100
                self.progress:setPercentage(percent)
            end
        else
            self.isPlayAnim=false
            self:yzj_shoReward()
            if self.cLayer then
                if self.tankBg then
                    self.tankBg:setVisible(false)
                end
                if self.roundPoint1 then
                    self.roundPoint1:setVisible(false)
                end
                if self.roundPoint2 then
                    self.roundPoint2:setVisible(false)
                end
                if self.progressBg then
                    self.progressBg:setVisible(false)
                end
                if self.progress then
                    self.progress:setVisible(false)
                end
                if self.cLayer then
                    self.cLayer:removeFromParentAndCleanup(true)
                    self.cLayer=nil
                end
                if self.cLayer1 then
                    self.cLayer1:removeFromParentAndCleanup(true)
                    self.cLayer1=nil
                end
            end
        end
    end

    if G_isToday(self.info.weets)==false then
        print("new day ........")
        accessoryVoApi:resetECData()
        self:updataUI()
    end
end


-----------------------------------军事演习-----------------------------------

-- 购买次数花金币
function taskDialogTab3:needGoldForchallenge()
    local buy_num = self.info.userarena.buy_num
    local buyChallengingTimesGold2 =  arenaCfg.buyChallengingTimesGold2

    local cost = 50
    local diNum = buy_num+1
    local num = SizeOfTable(buyChallengingTimesGold2)

    if diNum>num then
        cost=buyChallengingTimesGold2[num]
    else
        cost=buyChallengingTimesGold2[diNum]
    end
    return cost
end
-- 是否还能购买挑战次数
function taskDialogTab3:isCanBuyChallengeTimes()
    local buy_num = self.info.userarena.buy_num
    local diNum = buy_num+1

    local key = "vip"..playerVoApi:getVipLevel()
    local num = arenaCfg.buyChallengingTimes2[key]
    
    if diNum>num then
        return false
    end
    return true
end

--购买挑战次数
function taskDialogTab3:buyChangeNum()
    if bagVoApi:getItemNumId(292)>0 then
        local function buyNum()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_propSuccess"),30)
                    bagVoApi:useItemNumId(292,1)
                    self:updataUI()
                end
            end

            socketHelper:militaryBuy(2,callback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyNum,getlocal("dialog_title_prompt"),getlocal("arena_buyFightNumByP292"),nil,self.layerNum+1)
    else
        -- 首先判断是否可以购买
        if self:isCanBuyChallengeTimes()==false then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage10005"),nil,self.layerNum+1,nil)
            return
        end

        -- 购买次数
        local needCost = self:needGoldForchallenge()
        local gem=playerVoApi:getGems()-needCost
        if gem<0 then
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)
            return
        end

        local function buyNum()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_buyFightNumSuccess"),30)
                    local gem=playerVoApi:getGems()-needCost
                    playerVoApi:setGems(gem)
                    self:updataUI()
                end
            end

            socketHelper:militaryBuy(2,callback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyNum,getlocal("dialog_title_prompt"),getlocal("shanBattle_buyFightNum",{needCost,arenaCfg.buyNum}),nil,self.layerNum+1)
    end
end

--扫荡
function taskDialogTab3:jsyxSD()
    local attackList=self.info.userarena.attacklist
    local curNum=self.info.userarena.attack_count--已经使用次数
    local maxNum=self.info.userarena.attack_num--最大次数
    local canUseNum=maxNum-curNum--当前可用次数

    local function callback(fn,data)
        local cresult,retTb=base:checkServerData(data)
        if cresult==true then
            local reporttbs=retTb.data.reward
            if reporttbs then
               smallDialog:showShamRaidDialog(reporttbs,self.layerNum+1) 
            end
            self:updataUI()
        end
    end
    socketHelper:militaryBattleMany(attackList[5][1],canUseNum,callback)
end

--加速
function taskDialogTab3:jsyxJS()
    local cdTime=self.info.userarena.cdtime_at-base.serverTime--等待时间
    local costGold=arenaCfg.getGoldByTime(cdTime)
    local function accelerateNum()
        local function accelerateCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData and sData.data then
                local gem=playerVoApi:getGems()-costGold
                playerVoApi:setGems(gem)
                self:updataUI()
            end
        end

        socketHelper:militaryBuy(1,accelerateCallback)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),accelerateNum,getlocal("dialog_title_prompt"),getlocal("arena_buyAccelerate",{costGold}),nil,self.layerNum+1)
end

------------------------------------远征军扫荡-----------------------------------

--扫荡
function taskDialogTab3:yzjSD()
    local function reCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data and sData.data.reward then
            self.yzjSDrdTb=sData.data.reward
            self:initLoading()
        end
    end
    socketHelper:user_expedraid(reCallback)
end

-- 显示loading
function taskDialogTab3:initLoading()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionRaid/expeditionRaidImage.plist")
    local layer2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local loadingBg2 = CCSprite:create("public/expeditionRaid/expeditionRaidBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local tankBg2=CCSprite:createWithSpriteFrameName("raid_loading_icon.png")
    local tankSp12=CCSprite:createWithSpriteFrameName("raid_loading_nei_quan.png")
    local tankSp22=CCSprite:createWithSpriteFrameName("raid_loading_wai_quan.png")
    local progressBg2=CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local progress2=CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    if layer2 and loadingBg2 and tankBg2 and tankSp12 and tankSp22 and progressBg2 and progress2 then
    else
        self:yzj_shoReward()
        do return end
    end

    self.cLayer1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function ()end)
    self.cLayer1:setTouchPriority(-(self.layerNum-1)*20-5)
    self.cLayer1:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.cLayer1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.cLayer1:setOpacity(215)
    self.parentLayer:addChild(self.cLayer1,11)

    self.cLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    self.cLayer:setTouchPriority(-(self.layerNum-1)*20-5)
    self.cLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.cLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.cLayer:setScale(0.1)
    self.cLayer:runAction(CCScaleTo:create(0.5,1,1))
    self.cLayer:setOpacity(0)
    self.parentLayer:addChild(self.cLayer,12)
    
    local loadingBg = CCSprite:create("public/expeditionRaid/expeditionRaidBg.jpg")
    loadingBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(loadingBg)
    self.loadingBg=loadingBg
    local tankBg=CCSprite:createWithSpriteFrameName("raid_loading_icon.png")
    tankBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    tankBg:setOpacity(150)
    self.cLayer:addChild(tankBg)
    self.tankBg=tankBg

    local acFadeIn = CCFadeTo:create(0.4,255)
    local acFadeOut = CCFadeTo:create(0.4,150)
    local acSeq = CCSequence:createWithTwoActions(acFadeIn,acFadeOut)
    tankBg:runAction(CCRepeatForever:create(acSeq))

    -- 内圈
    local roundPoint1=CCSprite:createWithSpriteFrameName("raid_loading_nei_quan.png")
    roundPoint1:setAnchorPoint(ccp(0.5,0.5))
    roundPoint1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(roundPoint1)
    local rotateBy1=CCRotateBy:create(0.3,90)
    roundPoint1:runAction(CCRepeatForever:create(rotateBy1))
    self.roundPoint1=roundPoint1

    -- 外圈
    local roundPoint2=CCSprite:createWithSpriteFrameName("raid_loading_wai_quan.png")
    roundPoint2:setAnchorPoint(ccp(0.5,0.5))
    roundPoint2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(roundPoint2)
    local rotateBy2=CCRotateBy:create(0.3,-90)
    roundPoint2:runAction(CCRepeatForever:create(rotateBy2))
    self.roundPoint2=roundPoint2

    local progressBg=CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    progressBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
    self.cLayer:addChild(progressBg)
    self.progressBg=progressBg
    self.progress=CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    self.progress=CCProgressTimer:create(self.progress)
    self.progress:setType(kCCProgressTimerTypeBar)
    self.progress:setMidpoint(ccp(0,0))
    self.progress:setBarChangeRate(ccp(1,0))
    self.progress:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
    self.cLayer:addChild(self.progress)

    self.countDown=3
    self.isPlayAnim=true
    self.progress:setPercentage(0)

    local txtBg=LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(213,0,2,47),function ()end)
    txtBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,50))
    txtBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
    self.cLayer:addChild(txtBg)
    local nameSize=25 
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        nameSize=18
    end
    self.loadingTxt=GetTTFLabel(getlocal("expeditionRaidLoadDesc"),G_t5)
    self.loadingTxt:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
    self.cLayer:addChild(self.loadingTxt)
end

--重新开始
function taskDialogTab3:signAgainBtn()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionRestartSuccess"),G_t5)
            self:updataUI()
        end
    end
   socketHelper:expeditionReset(callback)
end

--是否所有奖励都领取了
function taskDialogTab3:isAllReward()
    local isAll=true
    if self.expedition.eid>1 then
        for i=1,self.expedition.eid-1 do
            if self:isReward(i)==false then
                isAll=false
            end
        end
    end
    return isAll
end

function taskDialogTab3:isReward(id)
    local isReward = false
    local rdTb=self.expedition.info.r or {}
    for k,v in pairs(rdTb) do
        if v==id then
            isReward = true
            break
        end
    end
    return isReward
end

--剩余重置次数
function taskDialogTab3:getLeftNum()
    local tNum=expeditionCfg.resetNum[playerVoApi:getVipLevel()+1]
    local num=self.expedition.reset
    local rNum=tNum-num
    return rNum
end

--是否可以扫荡，可以扫到第几关
function taskDialogTab3:isShowNewRaidBtn()
    --当前点亮几颗星星
    local acount = self.expedition.acount or 0
    --新版扫荡可以扫到第几关
    local canCN=self.expedition.info.raidgrade or 0
    --当前第几关
    local curCN=self.expedition.eid
    --是否通关了
    local isWin=self.expedition.info.win

    if isWin or acount<expeditionCfg.acount  then
        if curCN and canCN and curCN<canCN then
            return true,canCN
        end
    else
        return true,expeditionVoApi:getChallengeNum()
    end
    return false
end

--显示扫荡奖励
function taskDialogTab3:yzj_shoReward()
    self:updataUI()
    -- FormatItem2(self.yzjSDrdTb,true,true)

    local award=FormatItem(self.yzjSDrdTb) or {}
    for k,v in pairs(award) do
      G_addPlayerAward(v.type,v.key,v.id,v.num)
      if v.type=="h" and v.eType=="s" then
          local sid = "s"..v.id
          heroVoApi:addSoul(sid,v.num)
      end
    end
    local point=0
    local len=expeditionVoApi:getChallengeNum()
    for i=1,len do
        point=point+expeditionVoApi:getRewardPoint(i)
    end
    --print("addrewardpoint=",point)
    local reStr=G_showRewardTip(award,false)
    reStr=reStr..","..getlocal("expeditionPoints",{point})
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),reStr,30)
    require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
    newTipSmallDialog:showNewTipsDialog(award,self.layerNum+1)
    expeditionVoApi:reward(tag)
end

------------------------------------海兵方阵-----------------------------------
function taskDialogTab3:hbfz_showReward(item,layerNum,type)
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        self.parentLayer:addChild(self.rewardLayer,3)

        sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        sceneSp:setAnchorPoint(ccp(0,0))
        sceneSp:setPosition(ccp(0,0))
        sceneSp:setTouchPriority(-(layerNum-1)*20-1)
        self.rewardLayer:addChild(sceneSp)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",function ()end)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.rewardLayer:addChild(bigBg)
        local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
    end
    self:clearChildLayer()
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
            table.insert(self.addParticleTb,starParticleS)
        end
    end

    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,order,color)
        if parent then
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.addParticleTb,starParticleS)
        end
    end
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    
    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - 120)
        self.childLayer:addChild(titleBg)

        local gsize = 30
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
        end

        local lb=GetTTFLabel(getlocal("you_get_title"),G_t9)
        lb:setPosition(ccp(titleBg:getContentSize().width/2-15,titleBg:getContentSize().height/2))
        titleBg:addChild(lb)

        if base.harmonyversion == 1 then
            local num = SizeOfTable(item) or 1
            local systemCfg = G_getShenHeAward(type,true)
            local sureGetReward = FormatItem(systemCfg)[1]
            local addLb=GetTTFLabel(getlocal("sh_activity_equipSearch_buy_award",{sureGetReward.name,sureGetReward.num * num}),G_t5)
            addLb:setPosition(ccp(lb:getPositionX(), lb:getPositionY() - lb:getContentSize().height - 10))
            -- addLb:setColor(G_ColorEquipBlue)
            titleBg:addChild(addLb)

            local addLb = GetTTFLabel(getlocal("harmony_armorMatrix_recruit",{sureGetReward.name}),G_t5)
            addLb:setAnchorPoint(ccp(0.5,0.5))
            -- addLb:setColor(G_ColorYellow2)
            addLb:setPosition(ccp(G_VisibleSizeWidth/2,80))
            self.childLayer:addChild(addLb)
        end

        local function callback31()
            local function callback2()
                self:updataUI()
                self:disposeRewardLayer()
            end
            local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callback2,nil,getlocal("confirm"),G_t8)
            local btnMenu = CCMenu:create()
            btnMenu:addChild(menuItem)
            self.childLayer:addChild(btnMenu)
            btnMenu:setTouchPriority(-(layerNum-1)*20-4)
            btnMenu:setPositionY(140)

        end
        local posCfg,iconSc
        if SizeOfTable(item) == 1 then
            posCfg = {ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+50)}
            iconSc= 1
        else
            posCfg = {}
            local subH = 170
            local jiageH=135
            if(G_isIphone5() == true or G_isIphoneX() == true)then
                jiageH=170
                subH=subH+90
            else
                subH=subH+60
            end
            for k=1,10 do
                local i=math.ceil(k/3)
                local j=k%3
                if j==0 then
                    j=3
                end
                local pos=ccp(68+(j-1)*200+50, G_VisibleSizeHeight-subH-(i-1)*jiageH)
                if k==10 then
                    pos=ccp(68+(2-1)*200+50, G_VisibleSizeHeight-subH-(i-1)*jiageH)
                end
                table.insert(posCfg,pos)
            end
            iconSc= 1
        end

        local index = 1
        local equipIdTb = {}

        local function showItemInfo(tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
            local smallDialog=superEquipInfoDialog:new()
            smallDialog:init(layerNum+1,equipIdTb[tag],4)
        end

        local gsize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 20
        end
        for k,v in pairs(item) do
            local mIcon
            -- if v.type == "am" then
                mIcon=G_getItemIcon(v,100,true,layerNum)
                mIcon:setTouchPriority(-(layerNum-1)*20-5)
                table.insert(equipIdTb,v.key)
                mIcon:setTag(index)
            -- end

            if v.type=="am" and v.key=="exp" then
                local lvBg=CCSprite:createWithSpriteFrameName("amHeaderBg.png")
                lvBg:setAnchorPoint(ccp(1,0))
                lvBg:setPosition(ccp(mIcon:getContentSize().width-6,7))
                lvBg:setFlipX(true)
                mIcon:addChild(lvBg)
                local numLb=GetTTFLabel(FormatNumber(v.num),G_t11)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(mIcon:getContentSize().width-12,7))
                mIcon:addChild(numLb,1)
                lvBg:setScaleX((numLb:getContentSize().width+25)/lvBg:getContentSize().width)
                lvBg:setScaleY(numLb:getContentSize().height/lvBg:getContentSize().height)
            end

            local nameStr=v.name

            local fsize = 22
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                fsize=16
            end
            local nameLb = GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(ccp(mIcon:getContentSize().width/2,0))
            mIcon:addChild(nameLb)

            local color
            if v.type=="am" then
                if v.key~="exp" then
                    local cfg=armorMatrixVoApi:getCfgByMid(v.key)
                    color = cfg.quality
                    nameLb:setColor(armorMatrixVoApi:getColorByQuality(cfg.quality))
                end
            elseif v.type=="se" then
                local equipCfg = superEquipVoApi:getEquipCfgById(v.key)
                color = equipCfg.color
            end

            if mIcon then
                mIcon:setScale(0)
                mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                self.childLayer:addChild(mIcon,20+index)
                local ccMoveTo = CCMoveTo:create(0.2,posCfg[index])
                local ccScaleTo = CCScaleTo:create(0.2,iconSc)
                local callFunc3=CCCallFuncN:create(callback31)
                local moveAndScaleArr=CCArray:create()
                moveAndScaleArr:addObject(ccMoveTo)
                moveAndScaleArr:addObject(ccScaleTo)
                local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
                local function addParticle(icon)
                    if color~=nil and color>3 then 
                        local tag = icon:getTag()
                        showLotteryStarParticle(icon)
                        showBgParticle(self.childLayer,ccp(icon:getPosition()),(10+tag),color)
                    end
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(moveAndScaleSpawn)
                iconAcArr:addObject(callFunParticle)
                index = index + 1
                if index > SizeOfTable(item) then
                    index = 1
                    iconAcArr:addObject(callFunc3)
                end  
                local seq=CCSequence:create(iconAcArr)
                mIcon:runAction(seq)
            end
        end
        
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)
end

function taskDialogTab3:clearChildLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
end

function taskDialogTab3:disposeRewardLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

-------------------------------------补给线-----------------------------------
function taskDialogTab3:addFightPanel(bkg,bkgW,bkgH)
    self.showArroWTb[1]=true
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(bkgW,bkgH))
    backSprie:setPosition(ccp(0,0))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    bkg:addChild(backSprie,10)

    local idTb={}
    local dataTb={}
    local len=SizeOfTable( accessoryVoApi:getECCfg() )
    for ii=1,len do
        local cstNum=accessoryVoApi:canAttack(ii)
        if cstNum==3 then
            table.insert(idTb,-1)
            -- table.insert(dataTb,getlocal("task_tab3_fb_lab7"))
        elseif cstNum==4 then
            table.insert(idTb,-1)
            -- table.insert(dataTb,getlocal("task_tab3_fb_lab5"))
        else
            G_dayin(self.info.echallenge)
            if self.info.echallenge.echallenge.info[ii] and self.info.echallenge.echallenge.info[ii]==3 then
                table.insert(idTb,ii)
            else
                table.insert(idTb,-1)
                -- table.insert(dataTb,getlocal("task_tab3_fb_lab6"))
            end
        end
        table.insert(dataTb,getlocal("task_tab3_bjx_lab5",{ii}))
    end

    local titleStr=getlocal("task_tab3_bjx_lab3")
    local startNum=G_cache_getInt("taskDialogTab3_bjx_startNum")
    local endNum=G_cache_getInt("taskDialogTab3_bjx_endNum")

    print("cache.....startNum...",startNum,"endNum.....",endNum)

    local function callFun1(selectIdx)
        print("startNum.....",selectIdx,idTb[selectIdx])
        startNum=idTb[selectIdx]
        G_cache_setInt("taskDialogTab3_bjx_startNum",startNum)
    end
    local listView=CCListView:new()
    lvSp=listView:create(titleStr,dataTb,callFun1,self.layerNum,startNum,idTb)
    backSprie:addChild(lvSp)
    lvSp:setPosition(100,bkgH-70)

    local titleStr2=getlocal("task_tab3_bjx_lab4")
    local function callFun2(selectIdx)
        print("endNum.....",selectIdx,idTb[selectIdx],endNum)
        endNum=idTb[selectIdx]
        G_cache_setInt("taskDialogTab3_bjx_endNum",endNum)
    end
    local listView2=CCListView:new()
    lvSp2=listView2:create(titleStr2,dataTb,callFun2,self.layerNum,endNum,idTb)
    backSprie:addChild(lvSp2)
    lvSp2:setPosition(100,20)

    local stateStr=getlocal("activity_zjmgc_tab1_lb4",{playerVoApi:getEnergy(),G_playerEnergyMax})
    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setPosition(ccp(bkgW-90,bkgH-50))
    backSprie:addChild(stateLb)

    local function clkHandler(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if startNum<1 or endNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),30)
                do return end
            end

            --能量不足
            if accessoryVoApi:energyIsEnough()==false then
                local function buyEnergy()
                    local function refreshEnergy()
                        local stateStr=getlocal("activity_zjmgc_tab1_lb4",{playerVoApi:getEnergy(),G_playerEnergyMax})
                        stateLb:setString(stateStr)
                    end
                    G_buyEnergy(self.layerNum+1,refreshEnergy)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("backstage2001"),nil,4)
            else
                --扫荡
                local function raidCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.echallengeraid and sData.data.echallengeraid.report then
                            local raidReward=sData.data.echallengeraid.report
                            if raidReward and SizeOfTable(raidReward)==1 then
                                for k,v in pairs(raidReward) do
                                    if tonumber(v) and tonumber(v)<0 then
                                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("accessory_bag_full"),nil,self.layerNum+1)
                                        do return end
                                    end
                                end
                            end

                            local isFull=false
                            local eIsEnough=true
                            local rewardTab={}
                            rewardTab,eIsEnough,isFull=accessoryVoApi:raidUpdate(raidReward)
                            
                            --添加配件和碎片、原材料
                            if sData.data and sData.data.echallengeraid and sData.data.echallengeraid.reward then
                                local accessory=sData.data.echallengeraid.reward
                                accessoryVoApi:addNewData(accessory)
                            end

                            local cfg=accessoryVoApi:getEChallengeCfg()
                            local ecCfg=accessoryVoApi:getECCfg()

                            local title=getlocal("elite_challenge_raid_btn")
                            local content={}
                            local lbColor={}
                            
                            if rewardTab and SizeOfTable(rewardTab)>0 then
                                for k,v in pairs(rewardTab) do
                                    local awardTab=v.awardTab
                                    local id=v.id
                                    local eCfg=ecCfg["s"..id]
                                    local name=getlocal(eCfg.name)
                                  
                                  local rewardStr1=""
                                    local rewardStr2=""
                                    local qualityColor=G_ColorWhite
                                    for m,n in pairs(awardTab) do
                                        if n.type=="e" then
                                            local quality=0
                                            if n.eType=="a" then
                                                if n.id and accessoryCfg.aCfg[n.id] then
                                                    quality=tonumber(accessoryCfg.aCfg[n.id].quality)
                                                end
                                            elseif n.eType=="f" then
                                                if n.id and accessoryCfg.fragmentCfg[n.id] then
                                                    quality=tonumber(accessoryCfg.fragmentCfg[n.id].quality)
                                                end
                                            end
                                            qualityColor=accessoryVoApi:getColorByQuality(quality)
                                            rewardStr2 = rewardStr2 .. n.name .. " x" .. n.num .. ","
                                        else
                                            rewardStr1 = rewardStr1 .. n.name .. " x" .. n.num .. ","
                                        end
                                    end
                                    local showStr=getlocal("elite_challenge_raid_desc",{name})
                                    if rewardStr1 and rewardStr1~="" then
                                        rewardStr1=string.sub(rewardStr1,1,-2)
                                    end
                                    if rewardStr2 and rewardStr2~="" then
                                        rewardStr2=string.sub(rewardStr2,1,-2)
                                    end
                                    table.insert(content,{showStr,rewardStr1,rewardStr2})
                                    table.insert(lbColor,{G_ColorWhite,G_ColorWhite,qualityColor})
                                end
                                
                            end

                            local endRaidStr=""
                            if isFull==true then
                                endRaidStr=getlocal("accessory_bag_full")
                                table.insert(lbColor,G_ColorRed)
                            elseif eIsEnough==false then
                                endRaidStr=getlocal("elite_challenge_raid_energy")
                                table.insert(lbColor,G_ColorRed)
                            else
                                endRaidStr=getlocal("elite_challenge_raid_complete")
                                table.insert(lbColor,G_ColorGreen)
                            end
                            table.insert(content,endRaidStr)

                            local isOneByOne=true
                            local function raidContinue()
                                self:gotoRaid()
                            end

                            smallDialog:showECRaidDialog(title,content,true,self.layerNum+1,lbColor,raidContinue,isOneByOne)
                            if chapterTaskVoApi then
                                chapterTaskVoApi:addTaskProgressByType("jq16",SizeOfTable(rewardTab))
                            end
                            self:updataUI()
                        end
                    end
                end
                socketHelper:user_echallengeraid(startNum,endNum,raidCallback)
            end

        -- end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(1,0))
    btn:setScale(0.8)
    menu:setPosition(ccp(bkgW-20,20))

    local function backFun(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self.showArroWTb[1]=false
           self:refresh()
        -- end
    end
    local btn,menu,lb=G_getBtn("cclv_arrow1.png","cclv_arrow2.png",backFun,"",25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(0,0.5))
    btn:setScale(1.2)
    menu:setPosition(ccp(20,bkgH*0.5))
end

-------------------------------------副本-----------------------------------
function taskDialogTab3:addFightPanel_fb(bkg,bkgW,bkgH)
    self.showArroWTb[2]=true
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(bkgW,bkgH))
    backSprie:setPosition(ccp(0,0))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    bkg:addChild(backSprie,10)

    local cpInfo=checkPointVoApi:getUnlockCheckPointVo()
    local idTb={}
    local dataTb={}
    local idTb2={}
    local dataTb2={}

    local function getData2(zNum)
        idTb2={}
        dataTb2={}
        local gcfg=self.info.challenge
        local zHasNum=checkPointVoApi:getChapterNum()
        local sgcNum=(zNum-1)*zHasNum+1
        local egcNum=zNum*zHasNum
        print("challenge.....",sgcNum,egcNum)
        G_dayin(gcfg)
        for i=sgcNum,egcNum do
            local ix=i-sgcNum+1
            print(zNum,ix,sgcNum,egcNum,gcfg[i])
            if gcfg[i] and gcfg[i]==3 then
                table.insert(idTb2,ix)
            else
                table.insert(idTb2,-1)
                -- table.insert(dataTb2,getlocal("task_tab3_fb_lab6"))
            end
            table.insert(dataTb2,getlocal("task_tab3_bjx_lab5",{ix}))
            G_dayin(idTb2)
            G_dayin(dataTb2)
        end
    end

    for k1,v1 in pairs(cpInfo) do
        if v1.isUnlock then
            table.insert(idTb,k1)
            table.insert(dataTb,getlocal("task_tab3_fb_lab4",{k1}))
        -- else
        --     table.insert(idTb,-1)
        --     table.insert(dataTb,getlocal("task_tab3_fb_lab5"))
        end
    end

    local titleStr=getlocal("task_tab3_fb_lab2")
    local zNum=G_cache_getInt("taskDialogTab3_fb_zNum")
    local gNum=G_cache_getInt("taskDialogTab3_fb_gNum")
    getData2(zNum)

    print("cache.....zNum...",zNum,"gNum.....",gNum)

    local listView2=CCListView:new()

    local function callFun1(selectIdx)
        print("zNum.....",selectIdx,idTb[selectIdx])
        zNum=idTb[selectIdx]
        G_cache_setInt("taskDialogTab3_fb_zNum",zNum)
        getData2(zNum)
        listView2:setData(dataTb2,idTb2)
    end
    local listView=CCListView:new()
    lvSp=listView:create(titleStr,dataTb,callFun1,self.layerNum,zNum,idTb)
    backSprie:addChild(lvSp)
    lvSp:setPosition(100,bkgH-70)

    local titleStr2=getlocal("task_tab3_fb_lab3")
    local function callFun2(selectIdx)
        print("gNum.....",selectIdx,idTb2[selectIdx])
        gNum=idTb2[selectIdx]
        G_cache_setInt("taskDialogTab3_fb_gNum",gNum)
    end
    lvSp2=listView2:create(titleStr2,dataTb2,callFun2,self.layerNum,gNum,idTb2)
    backSprie:addChild(lvSp2)
    lvSp2:setPosition(100,20)

    local stateStr=getlocal("activity_zjmgc_tab1_lb4",{playerVoApi:getEnergy(),G_playerEnergyMax})
    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setPosition(ccp(bkgW-90,bkgH-50))
    backSprie:addChild(stateLb)

    local function clkHandler(tag,object)
        print(gNum,zNum,"111111")
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if gNum<1 or zNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),30)
                do return end
            end

            print(gNum,zNum,"111111")
            local vip = playerVoApi:getVipLevel()
            if playerVoApi:getVipLevel()<3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("challenge_raid_VipLimit",{3}),30)
                return 
            else
                local zHasNum=checkPointVoApi:getChapterNum()
                local targetNum=(zNum-1)*zHasNum+gNum
                print(zNum,zHasNum,gNum,targetNum,"......xxxxxxx")

                local maxsid=zNum*16
                local minsid=maxsid-15

                local function showStoryScene(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        local function callBack3()
                            print("updateLb....")
                            self:refresh()
                        end
                        local td=tankStoryDialog:new(targetNum+10000,nil,nil,nil,nil,nil,nil,callBack3)
                        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
                        sceneGame:addChild(dialog,7)
                    end
                end
                socketHelper:challengelist(minsid,maxsid,showStoryScene)
            end
        -- end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(1,0))
    btn:setScale(0.8)
    menu:setPosition(ccp(bkgW-20,20))

    local function backFun(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self.showArroWTb[2]=false
           self:refresh()
        -- end
    end
    local btn,menu,lb=G_getBtn("cclv_arrow1.png","cclv_arrow2.png",backFun,"",25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(0,0.5))
    btn:setScale(1.2)
    menu:setPosition(ccp(20,bkgH*0.5))
end

-------------------------------------装备探索----------------------------------
function taskDialogTab3:addFightPanel_zbts(bkg,bkgW,bkgH)
    self.showArroWTb[3]=true
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(bkgW,bkgH))
    backSprie:setPosition(ccp(0,0))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    bkg:addChild(backSprie,10)

    heroEquipChallengeVoApi:formatData(self.info.hchallenge)
    local curZnum=heroEquipChallengeVoApi:getUnlockChapter()
    local maxZnum=heroEquipChallengeVoApi:getShowMaxPointNum()
    local idTb={}
    local dataTb={}
    local idTb2={}
    local dataTb2={}

    local function getData2(zNum)
        idTb2={}
        dataTb2={}
        local gcfg=self.info.challenge2
        local zHasNum=hChallengeCfg.chapterNum
        local needStarNum=hChallengeCfg.sweepStar
        local sgcNum=(zNum-1)*zHasNum+1
        local egcNum=zNum*zHasNum

        for i=sgcNum,egcNum do
            local ix=i-sgcNum+1
            print(zNum,ix,sgcNum,egcNum,gcfg[i])
            if gcfg[i] and gcfg[i]>=needStarNum then
                table.insert(idTb2,ix)
            else
                table.insert(idTb2,-1)
                -- table.insert(dataTb2,getlocal("task_tab3_fb_lab6"))
            end
                table.insert(dataTb2,getlocal("task_tab3_bjx_lab5",{ix}))
            G_dayin(idTb2)
            G_dayin(dataTb2)
        end
    end

    for i2=1,maxZnum do
        if i2<=curZnum then
            table.insert(idTb,i2)
            table.insert(dataTb,getlocal("task_tab3_fb_lab4",{i2}))
        -- else
        --     table.insert(idTb,-1)
        --     table.insert(dataTb,getlocal("task_tab3_fb_lab5"))
        end
    end

    local titleStr=getlocal("task_tab3_fb_lab2")
    local zNum=G_cache_getInt("taskDialogTab3_zbfb_zNum")
    local gNum=G_cache_getInt("taskDialogTab3_zbfb_gNum")
    getData2(zNum)

    local stateLb2=GetTTFLabel("",G_getLS(20,18))
    stateLb2:setAnchorPoint(ccp(1,0.5))
    stateLb2:setPosition(ccp(bkgW-45,bkgH-20))
    backSprie:addChild(stateLb2)

    local function updateLb()
        print("1........",zNum,gNum)
        if zNum>0 and gNum>0 then
            local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(zNum,gNum)
            if stateLb2 then
                stateLb2:setString(getlocal("arena_numLeft",{curNum}))
            end
        end
    end
    updateLb()

    print("cache.....zNum...",zNum,"gNum.....",gNum)

    local listView2=CCListView:new()

    local function callFun1(selectIdx)
        print("zNum.....",selectIdx,idTb[selectIdx])
        zNum=idTb[selectIdx]
        updateLb()
        G_cache_setInt("taskDialogTab3_zbfb_zNum",zNum)
        getData2(zNum)
        listView2:setData(dataTb2,idTb2)
    end
    local listView=CCListView:new()
    lvSp=listView:create(titleStr,dataTb,callFun1,self.layerNum,zNum,idTb)
    backSprie:addChild(lvSp)
    lvSp:setPosition(100,bkgH-70)

    local titleStr2=getlocal("task_tab3_fb_lab3")
    local function callFun2(selectIdx)
        print("gNum.....",selectIdx,idTb2[selectIdx])
        gNum=idTb2[selectIdx]
        updateLb()
        G_cache_setInt("taskDialogTab3_zbfb_gNum",gNum)
    end
    lvSp2=listView2:create(titleStr2,dataTb2,callFun2,self.layerNum,gNum,idTb2)
    backSprie:addChild(lvSp2)
    lvSp2:setPosition(100,20)

    local stateStr=getlocal("activity_zjmgc_tab1_lb4",{playerVoApi:getEnergy(),G_playerEnergyMax})
    local stateLb=GetTTFLabelWrap(stateStr,G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setPosition(ccp(bkgW-90,bkgH-50))
    backSprie:addChild(stateLb)

    local function clkHandler(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if gNum<1 or zNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),30)
                do return end
            end

            local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(zNum,gNum)
            if curNum<=0 then
                local curResetNum,maxResetNum,gold,vipLevel,maxVipLevel=heroEquipChallengeVoApi:getResetNumAndGold(zNum,gNum)
                if curResetNum>=maxResetNum then
                    if vipLevel>=maxVipLevel then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("equip_sweep_tip2"),nil,self.layerNum+1)
                    else
                        local str = getlocal("equip_sweep_tip2").."\n"..getlocal("equip_sweep_tip3",{vipLevel})
                        local function gotoVipHandler()
                            vipVoApi:showRechargeDialog(self.layerNum+1,2)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoVipHandler,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1,nil,nil,nil,getlocal("gotoVip"))
                    end
                else
                    local str2 = getlocal("equip_sweep_tip4",{gold,curResetNum})
                    local function resetHandler()
                        local sid = heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(zNum,gNum)
                        local function resetCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data and sData.data.hchallenge then
                                    heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                                    self:updataUI()
                                    --弹出重置攻打次数成功的飘窗
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_buy_attacknum_success"),30)                      
                                end
                            end
                        end
                        if playerVoApi:getGems()<gold then 
                            GemsNotEnoughDialog(nil,nil,gold-playerVoApi:getGems(),self.layerNum+1,gold)
                            return
                        end
                        socketHelper:equipBuyrestnum(sid,resetCallBack)
                    end
                    local function cancleCallBack()
                        if self.parentDialog then
                            self.parentDialog:close()
                        end
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetHandler,getlocal("dialog_title_prompt"),str2,nil,self.layerNum+1,nil,nil,nil)
                end
            else
                local zHasNum=heroEquipChallengeVoApi:getChapterNum()
                local targetNum=(zNum-1)*zHasNum+gNum
                local function callbackHandler5(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.hchallenge then
                            heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                        end
                        local function callBack3()
                            print("updateLb....")
                            self:updataUI()
                        end
                        local td=tankStoryDialog:new(nil,nil,nil,nil,nil,{targetNum,callBack3},nil,callBack3)
                        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
                        sceneGame:addChild(dialog,7)
                    end
                end
                socketHelper:getEquipExploreList(targetNum,targetNum,callbackHandler5)
            end
        -- end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",clkHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,backSprie,13)
    btn:setAnchorPoint(ccp(1,0))
    btn:setScale(0.8)
    menu:setPosition(ccp(bkgW-20,20))

    local function backFun(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self.showArroWTb[3]=false
           self:refresh()
        -- end
    end
    local btn,menu,lb=G_getBtn("cclv_arrow1.png","cclv_arrow2.png",backFun,"",25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(0,0.5))
    btn:setScale(1.2)
    menu:setPosition(ccp(20,bkgH*0.5))
end

-------------------------------------徽章系统----------------------------------
function taskDialogTab3:addFightPanel_hzxt(bkg,bkgW,bkgH)
    self.showArroWTb[4]=true
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ccListView.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(bkgW,bkgH))
    backSprie:setPosition(ccp(0,0))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    bkg:addChild(backSprie,10)

    medalVoApi:initFuBenData(self.info.badgechallenge)

    local titleStr=getlocal("task_tab3_fb_lab2")
    local chapterIndex=G_cache_getInt("taskDialogTab3_hzxt_zNum")
    local selectIndex=G_cache_getInt("taskDialogTab3_hzxt_gNum")
    local isActive = false
    if chapterIndex and chapterIndex > 0 then
        isActive = medalVoApi:getFuBenIsActive(chapterIndex)
    end
    if chapterIndex == nil or chapterIndex == 0 or selectIndex == nil or selectIndex == 0 or isActive == false then
        chapterIndex = medalVoApi:getFuBenActiveChapterIndex()
        selectIndex = 1
        G_cache_setInt("taskDialogTab3_hzxt_zNum",chapterIndex)
        G_cache_setInt("taskDialogTab3_hzxt_gNum",selectIndex)
    end
   
    local openWeekStr = medalVoApi:getFuBenActiveStr(chapterIndex)
    if openWeekStr then
      local openWeekLb = GetTTFLabel(openWeekStr,G_t5)
      openWeekLb:setAnchorPoint(ccp(0.5,0.5))
      openWeekLb:setPosition(245,bkgH-40)
      backSprie:addChild(openWeekLb)
    end

    local chapterCfg = medalVoApi:getFubenCfgByIndex(chapterIndex,0)

    local idTb = {}
    local passNum
    for i=1,SizeOfTable(chapterCfg) do
      if passNum and passNum == 0 then --上一关未通关
        idTb[i] = -1
      else
        passNum = medalVoApi:getFuBenPassNum(chapterIndex,i)
        idTb[i] = passNum
      end
    end

    local function callFun1(selectIdx)
        selectIndex=selectIdx
        G_cache_setInt("taskDialogTab3_hzxt_gNum",selectIndex)
    end
    require "luascript/script/game/scene/gamedialog/medal/medalListView"
    local listView=medalListView:new()
    local listLayer=listView:create(callFun1,self.layerNum,selectIndex,idTb,-(self.layerNum-1)*20-11)
    backSprie:addChild(listLayer)
    listLayer:setPosition(100,30)

    local stateLb=GetTTFLabelWrap("",G_getLS(20,18),CCSizeMake(210,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb:setAnchorPoint(ccp(0.5,0.5))
    stateLb:setPosition(ccp(bkgW-90,bkgH-50))
    backSprie:addChild(stateLb)

    local btnRaid,btnTo

    local function refreshBtns()
        local leftTimes = medalVoApi:getLeftFuBenNum()
        stateLb:setString(getlocal("super_weapon_challenge_num")..leftTimes)
        if leftTimes > 0 then
            stateLb:setColor(G_ColorWhite)
        else
            stateLb:setColor(G_ColorRed)
        end
        if btnRaid and btnTo then
            local showRaid = false
            if leftTimes > 0 then
                showRaid = true
            else
                local hasBuyNum = medalVoApi:getBuyNum()
                local canBuyNum = medalVoApi:getFuBenMaxBuyNum()
                if (canBuyNum-hasBuyNum)>0 then -- 可以购买
                    showRaid = true
                else
                    showRaid = false
                end
            end
            if showRaid == true then
                btnRaid:setPosition(ccp(bkgW-20,20))
                btnTo:setPosition(ccp(999999,20))
            else
                btnRaid:setPosition(ccp(999999,20))
                btnTo:setPosition(ccp(bkgW-20,20))
            end
        end
    end

    local function raidHandler(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if chapterIndex<1 or selectIndex<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),30)
            do return end
        end

        local function nextHandler()
          require "luascript/script/game/scene/gamedialog/medal/medalTroopsDialog"
          local td=medalTroopsDialog:new(chapterIndex,selectIndex,0,refreshBtns)
          local tbArr={}
          local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,self.layerNum+1)
          sceneGame:addChild(dialog,self.layerNum+1)
        end
        local passNum = medalVoApi:getFuBenPassNum(chapterIndex,selectIndex)
        if passNum < medalVoApi:getFuBenRaidNeedPassNum() then
            local function sureCallBack()
                medalVoApi:showMedalFuBenDialog(self.layerNum)
                if self.parentDialog then
                    self.parentDialog:close()
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("medal_fuben_raid_notTip1"),nil,self.layerNum+1)
        elseif medalVoApi:getLeftFuBenNum() > 0 then
            nextHandler()
        else -- 如果次数不足，则需要购买
            local hasBuyNum = medalVoApi:getBuyNum()
            local canBuyNum = medalVoApi:getFuBenMaxBuyNum()
            if (canBuyNum-hasBuyNum)>0 then -- 可以购买
                local useGems = medalVoApi:getFuBenBuyNumCost()
                local function onConfirm()
                  -- 判断钻石是否足够
                  local needGem = useGems - playerVoApi:getGems()
                  if needGem>0 then
                      GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,useGems)
                  else
                      local function buyCallBack()
                        -- self:refreshNumLb()
                        nextHandler()
                      end
                      medalVoApi:buyFuBenNum(buyCallBack)
                  end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"), getlocal("medal_fuben_num_not_enough").."\n"..getlocal("medal_fuben_buyNum_prompt",{useGems,medalVoApi:getFuBenEachBuyNum(),hasBuyNum,canBuyNum}),nil,self.layerNum+1)
            else -- 无法购买，无法扫荡
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_noCanFight"),28)
            end
        end
        -- end
    end
    local btn,menu,lb=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",raidHandler,getlocal("elite_challenge_raid_btn"),25,self.layerNum,backSprie,13)
    btn:setAnchorPoint(ccp(1,0))
    btn:setScale(0.8)
    btnRaid = menu

    
    local function toHandler(tag,object)
        medalVoApi:showMedalFuBenDialog(self.layerNum)
        if self.parentDialog then
            self.parentDialog:close()
        end
    end
    local btn2,menu2,lb2=G_getBtn("BtnCancleSmall.png","BtnCancleSmall_Down.png",toHandler,getlocal("medal_fuben_gotoBen"),25,self.layerNum,backSprie,13)
    btn2:setAnchorPoint(ccp(1,0))
    btn2:setScale(0.8)
    btnTo = menu2

    refreshBtns()

    local function backFun(tag,object)
        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self.showArroWTb[4]=false
            self:refresh()
        -- end
    end
    local btn,menu,lb=G_getBtn("cclv_arrow1.png","cclv_arrow2.png",backFun,"",25,self.layerNum,backSprie,12)
    btn:setAnchorPoint(ccp(0,0.5))
    btn:setScale(1.2)
    menu:setPosition(ccp(20,bkgH*0.5))
end
