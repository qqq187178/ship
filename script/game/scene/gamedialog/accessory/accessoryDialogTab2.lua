accessoryDialogTab2={}

function accessoryDialogTab2:new( ... )
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.resetBtn=nil
    self.raidBtn=nil
    self.leftLb=nil
    self.descLb=nil
    self.sidx=nil

    G_ap("public/acNewUI")
    G_ap("boatImage/newUI2/newUI_bjx")
    return nc
end

function accessoryDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
	self:doUserHandler()

    return self.bgLayer
end


function accessoryDialogTab2:initTableView()
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-80-135-188),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,135))
    self.bgLayer:addChild(self.tv, 3)
    self.tv:setMaxDisToBottomOrTop(120)

    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq16" then
        local ecCfg=accessoryVoApi:getECCfg()
        local recoverPoint = nil
        for i = 1, SizeOfTable(ecCfg), 1 do
            local canAttack=accessoryVoApi:canAttack(i)
            if canAttack == 0 then
                recoverPoint = i
                break
            end
        end
        if recoverPoint then
            self.tv:recoverToRecordPoint(ccp(0,(recoverPoint-SizeOfTable(ecCfg))*130+G_SH-536))
        else
            chapterTaskVoApi:stopCurStep()
        end
    end
    
end

function accessoryDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local ecCfg=accessoryVoApi:getECCfg()
		return SizeOfTable(ecCfg)
	elseif fn=="tableCellSizeForIndex" then
        if self.sidx==idx then
	       return CCSizeMake(G_SW,130+120)
        else
	       return CCSizeMake(G_SW,130)
        end
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth=G_SW-10
        local cellHeight=125
		
		local cfg=accessoryVoApi:getEChallengeCfg()
		local ecDetailCfg=accessoryVoApi:getECCfg()
        local ecCfg=ecDetailCfg["s"..(idx+1)]
		local maxStar=cfg.starNum

		local ecVo=accessoryVoApi:getECVo()
		local star=0
		if ecVo and ecVo.info and ecVo.info[idx+1] then
			star=tonumber(ecVo.info[idx+1]) or 0
		end

        local cellH=130
        if self.sidx==idx then
            cellH=130+120
        end
        local backSprie=G_addSp(cell, ccp(5,cellH-5), "newUI_bjx_2.png", {anchorCcp=ccp(0,1), childNum=1})
  
		local pic="info_"..ecCfg.icon
		local tankIcon = CCSprite:createWithSpriteFrameName(pic)
		local scale=(180/tankIcon:getContentSize().width)
		tankIcon:setScale(scale)
        tankIcon:setAnchorPoint(ccp(0.5,0.5))
      	tankIcon:setPosition(ccp(20+tankIcon:getContentSize().width/2*scale,cellHeight/2))
        backSprie:addChild(tankIcon,1)
		
		local cName=GetTTFLabelWrap(getlocal(ecCfg.name),G_t5,CCSizeMake(backSprie:getContentSize().width-140,100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        cName:setAnchorPoint(ccp(0,1))
		cName:setPosition(220,cellHeight-15)
		backSprie:addChild(cName,1)

		local starNum=star --星数
        local starSize=36
        local spaceWidth=starSize+2
        for i=1,maxStar do
            local cStar
            if i<=starNum then
                cStar=CCSprite:createWithSpriteFrameName("newUI_star.png")
            else
                cStar=CCSprite:createWithSpriteFrameName("newUI_starBkg.png")
            end
            cStar:setAnchorPoint(ccp(0.5,0.5))
            cStar:setPosition(ccp(220+starSize/2+spaceWidth*(i-1),20+starSize/2))
            backSprie:addChild(cStar,1)
        end

        local iconSize=70

	    local function attackHandler(tag,object)
            PlayEffect(audioCfg.mouseClick)
            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if(accessoryVoApi:getGuideStep()>0)then
                    accessoryVoApi:setGuideStep(-1)
                    accessoryGuideMgr:endNewGuid()
                end
                local canAttack=accessoryVoApi:canAttack(idx+1)
                if canAttack~=0 then
                    if canAttack==2 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("accessory_bag_full"),nil,self.layerNum+1)
                    elseif canAttack==1 then
                        local function buyEnergy()
                            G_buyEnergy(self.layerNum+1)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
                    end
                    do return end
                end

                --tag 关卡id
                require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
                local td=tankStoryDialog:new(nil,nil,nil,tag)
                local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
    
                if G_getCache("hcgc_task_guid11")=="true" then
                    hcgcGuide:toNextStep(11, 5, "hcgc_task_guid11")
                end
            -- end
        end

        --是否能攻打关卡 0：可以，1：能量不足，2：仓库不足，3：关卡已经被击杀，4：关卡未解锁，5.没有数据id
        local canAttack=accessoryVoApi:canAttack(idx+1)

        if canAttack<3 then
    	    local menuItemAttack=GetButtonItem("ac_newArrow.png","ac_newArrow.png","ac_newArrow.png",attackHandler,idx+1,nil,0)
    	    local scale1=1.2
    	    menuItemAttack:setScale(scale1)
    		local menuAttack=CCMenu:createWithItem(menuItemAttack)
            menuAttack:setAnchorPoint(ccp(0.5,0.5))
            menuAttack:setPosition(ccp(cellWidth-60,60))
    	    menuAttack:setTouchPriority(-(self.layerNum-1)*20-2)
    	    backSprie:addChild(menuAttack,1)

            if self.isShowEff==nil then
                self.isShowEff=true
                local function callFun( ... )
                    self.isShowEff=nil
                end
                local ctb={
                    {taskType="jq16", parent=backSprie, posTb=ccp(cellWidth-60,60), callFun=callFun},
                }
                G_checkTaskGuide(ctb)
            end

            local function clkFun(a,b,tag)
                attackHandler(tag)
            end
            G_addScale9Sp(backSprie, ccp(cellWidth,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(150, G_getH(backSprie)), {layerNum=self.layerNum, anchorCcp=ccp(1,0), childNum=2, touchNum=3, opacity=0, callFun=clkFun, tag=idx+1})
        else
            local fColor=G_ColorRed
            local tipStr
            if canAttack==3 then
                tipStr=getlocal("newUI_speed_lb6")
                fColor=G_ColorEquipGreen
            elseif canAttack==4 then
                local needLv=ecCfg.unlockLv
                local playerLv=playerVoApi:getPlayerLevel()
                if playerLv<needLv then
                    tipStr=getlocal("newUI_speed_lb7", {needLv})
                else
                    tipStr=getlocal("newUI_speed_lb9")
                end
            end
            G_addWrapLb(backSprie, ccp(444, 60), tipStr, G_getLS(22,20), 180, {anchorCcp=ccp(0,0.5), childNum=2, lbType="center", fColor=fColor})
        end

        if self.sidx==idx then
            local cbkg=G_addSp(cell, ccp(G_SW*0.5, 120), "newUI_line2.png", {anchorCcp=ccp(0.5, 1)})
            G_addLb(cbkg, ccp(G_getW(cbkg)*0.5, G_getH(cbkg)*0.5), getlocal("newUI_speed_lb8"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})

            local index=(idx+1)
            local cfg=accessoryVoApi:getEChallengeCfg()
            local ecDetailCfg=accessoryVoApi:getECCfg()
            local ecCfg=ecDetailCfg["s"..index]


            local ecVo=accessoryVoApi:getECVo()
            local star=0
            if ecVo and ecVo.info and ecVo.info[idx+1] then
                star=tonumber(ecVo.info[idx+1]) or 0
            end

            local tipStrTab={" "}
            local colorTab={G_ColorWhite}
            local bkgStr={"greenBg.png", "blueBg.png", "purpleBg.png", "orangeBg.png"}

            local tipStrData=accessoryVoApi:eChallengeTipStr(index)
            -- [[[1,2,3,4],[1,2,3,4],[1,2,3,4],{}],[{},{},{},{}],["p1","p2","p3"]]

            local rdW=65
            local iconSize=60
            local sx=0
            local sy=10
            local iconTb={}
            for k,v in pairs(tipStrData[1]) do
                if #v>0 then
                    local rd={bjx={}}
                    rd.bjx["bjx"..k..k]=1
                    rd=FormatItem(rd)[1]
                    local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), rdW, rd, {anchorCcp=ccp(0,0), touchNum=2})
                    icon:setScale(iconSize/G_getW(icon))
                    table.insert(iconTb, icon)
                end
            end
            for k,v in pairs(tipStrData[2]) do
                if #v>0 then
                    local rd={bjx={}}
                    rd.bjx["bjx"..k]=1
                    rd=FormatItem(rd)[1]
                    local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), rdW, rd, {anchorCcp=ccp(0,0), touchNum=2})
                    icon:setScale(iconSize/G_getW(icon))
                    table.insert(iconTb, icon)
                end
            end
            iconTb=G_reverseTable(iconTb)

            -- 新加的一些奖励
            local ecCfg=accessoryVoApi:getECCfg()
            local propbonus2=ecCfg["s"..index].propbonus2
            local rFormat=FormatItem(propbonus2, nil, true)
            for i=1, #rFormat, 1 do
                local icon = G_getItemIcon(rFormat[i],iconSize,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0, 0))
                icon:setPosition(ccp(sx, sy))
                cell:addChild(icon)

                table.insert(iconTb, i, icon)
            end

            for k,v in pairs(tipStrData[3]) do
                local rd={e={}}
                rd.e[v]=1
                rd=FormatItem(rd)[1]
                local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), rdW, rd, {anchorCcp=ccp(0,0), touchNum=2})
                icon:setScale(iconSize/G_getW(icon))
                table.insert(iconTb, icon)
            end

            for k,v in pairs(iconTb) do
                local sx=(G_SW-#iconTb*iconSize-(#iconTb-1)*10)/2
                -- G_getCenterSx(G_SW-10, rdW, #iconTb, 5)-iconSize*0.5
                v:setPosition(sx+(iconSize+10)*(k-1), sy)
            end
        end
	    
	    local function touch(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		        if newGuidMgr:isNewGuiding()==true then
		        	do return end
		        end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local recordPoint=self.tv:getRecordPoint()
                if self.sidx==idx then
                    self.sidx=nil
                    if idx==0 then
                        recordPoint.y=recordPoint.y+120
                    end
                else
                    if idx==0 then
                        recordPoint.y=recordPoint.y-120
                    end
                    self.sidx=idx
                end
                self.tv:reloadData()

                self.tv:recoverToRecordPoint(recordPoint)
			end
        end

	    local menuItemDesc=GetButtonItem("newUI_box.png","newUI_box.png","newUI_box.png",touch,idx+101,nil,0)
	    local menuDesc=CCMenu:createWithItem(menuItemDesc)
        menuDesc:setAnchorPoint(ccp(0,1))
        menuDesc:setPosition(ccp(36,88))
	    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(menuDesc,1)

        G_addScale9Sp(backSprie, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(500, G_getH(backSprie)), {layerNum=self.layerNum, anchorCcp=ccp(0,0), childNum=3, touchNum=2, opacity=0, callFun=touch, tag=idx+1})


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

function accessoryDialogTab2:tick()

end


function accessoryDialogTab2:doUserHandler()
    local cfg=accessoryVoApi:getEChallengeCfg()
    local leftResetNum=accessoryVoApi:getLeftResetNum()
    local topBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "newUI_bjx_bkg.jpg", {anchorCcp=ccp(0.5,1), childNum=1})

    local leftNum=accessoryVoApi:getLeftECNum()
    local leftNumStr=getlocal("elite_challenge_attack_left",{leftNum})
    self.leftLb=G_addWrapLb(topBkg, ccp(20, 10), leftNumStr, G_getLS(22,20), 600, {anchorCcp=ccp(0,0), childNum=2, lbType="center"})

    local function tipTouch()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("elite_challenge_desc_6")," ",getlocal("elite_challenge_desc_5")," ",getlocal("elite_challenge_desc_4")," ",getlocal("elite_challenge_desc_3")," ",getlocal("elite_challenge_desc_2")," ",getlocal("elite_challenge_desc_1")," "},G_t5,{nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil})
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    G_addBtn(topBkg, self.layerNum, ccp(G_getW(topBkg)-20, G_getH(topBkg)-20), "", "BtnInfor.png","BtnInfor_Down.png", tipTouch, {anchorCcp=ccp(1,1), touchNum=5, scale=1.2})
    
    local bottomBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "ac_newBkg.jpg", {anchorCcp=ccp(0.5,0), childNum=1})

    local function resetHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local resetGemsTab=cfg.resetGems
        local usedResetNum=accessoryVoApi:getUsedResetNum()
        if usedResetNum>=accessoryVoApi:getResetMaxNum() then
            do return end
        end
        local resetGems=resetGemsTab[usedResetNum+1]
        if(activityVoApi:checkActivityEffective("accessoryFight"))then
            resetGems=resetGems*activityCfg.accessoryFight.serverreward.reducePrice
        end
        -- local resetGems=0    --测试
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
                            self:refresh()

                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_reset_success"),30)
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
    self.resetBtn=G_addBtn(bottomBkg, self.layerNum, ccp(G_SW*0.25, 5), getlocal("elite_challenge_reset_btn"), "BtnRechargeSmall.png","BtnRechargeSmall_Down.png", resetHandler, {anchorCcp=ccp(0.5,0), touchNum=5})
    local leftResetNum=accessoryVoApi:getLeftResetNum()
    if leftResetNum>0 then
        self.resetBtn:setEnabled(true)
    else
        self.resetBtn:setEnabled(false)
    end

	local function raidHandler()
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:gotoRaid()
	end
    self.raidBtn=G_addBtn(bottomBkg, self.layerNum, ccp(G_SW*0.75, 5), getlocal("elite_challenge_raid_btn"), "BtnOkSmall.png","BtnOkSmall_Down.png", raidHandler, {anchorCcp=ccp(0.5,0), touchNum=5})

    local leftResetNum=accessoryVoApi:getLeftResetNum()
    local descStr=getlocal("elite_challenge_reset_num",{leftResetNum})
    self.descLb=G_addWrapLb(bottomBkg, ccp(20, 90), descStr, G_getLS(22,20), 600, {anchorCcp=ccp(0,0), childNum=2, lbType="center"})
end

-- 扫荡奖励提示弹板
function accessoryDialogTab2:gotoRaid()
    local function raidCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.echallengeraid and sData.data.echallengeraid.report then
                local raidReward=sData.data.echallengeraid.report

                -- local raidReward={
                --     s1={e={p3=1},u={honors=5,exp=200}},
                --     s2={e={p3=1},u={honors=5,exp=400}},
                --     s3={e={p1=1},u={honors=5,exp=600}},
                --     s4={e={p3=1},u={honors=5,exp=800}},
                --     s5={e={p2=1},u={honors=5,exp=1000}},
                --     s6={e={p2=1},u={honors=5,exp=1200}},
                --     s7={e={a57=1},u={honors=5,exp=1400}},
                --     s8={e={a17=1},u={honors=5,exp=1600}},
                --     s9={e={a25=1},u={honors=5,exp=1900}},
                --     s10={e={a9=1},u={honors=5,exp=2200}},
                --     s11={e={f46=1},u={honors=5,exp=2400}},
                --     s14={e={p1=1},u={honors=5,exp=3800}},
                -- }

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

                self:refresh()

                local cfg=accessoryVoApi:getEChallengeCfg()
                local ecCfg=accessoryVoApi:getECCfg()

                local title=getlocal("elite_challenge_raid_btn")
                local content={}
                local lbColor={}
                local raidTimes = 0
                if rewardTab and SizeOfTable(rewardTab)>0 then
                    for k,v in pairs(rewardTab) do
                        local awardTab=v.awardTab
                        local id=v.id
                        local eCfg=ecCfg["s"..id]
                        local name=getlocal(eCfg.name)
                        -- local tankStr=""
                        -- local tank=eCfg.tank
                        -- for m,n in pairs(tank) do
                        --  local item=getItem(n[1],"o")
                        --  local tankName=item[1] or ""
                        --  tankStr=tankStr..tankName.." x"..n[2]..","
                        -- end
                        -- tankStr=string.sub(tankStr,1,-2)
                        -- local rewardStr=G_showRewardTip(rewardTab[k],false,true)
                        local rewardStr1=""
                        local rewardStr2=""
                        local qualityColor=G_ColorWhite
                        local rewardTb = {}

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
                            table.insert(rewardTb, n)
                        end
                        local showStr=getlocal("elite_challenge_raid_desc",{name})
                        if rewardStr1 and rewardStr1~="" then
                            rewardStr1=string.sub(rewardStr1,1,-2)
                            -- showStr=showStr.."\n"..rewardStr1
                        end
                        if rewardStr2 and rewardStr2~="" then
                            rewardStr2=string.sub(rewardStr2,1,-2)
                            -- showStr=showStr.."\n"..rewardStr2
                        end
                        -- table.insert(content,showStr)
                        -- table.insert(lbColor,G_ColorWhite)                        
                        table.insert(content,{showStr,rewardTb})
                        table.insert(lbColor,{G_ColorWhite,G_ColorWhite,qualityColor})
                        raidTimes = raidTimes + 1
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
                if raidTimes > 0 and chapterTaskVoApi then
                    chapterTaskVoApi:addTaskProgressByType("jq16",raidTimes)
                end
            end
        end
    end
    --是否能扫荡关卡 0：可以，1：vip等级不够，2：没有剩余的3星关卡，3：仓库不足，4：能量不足
    local canRaid,needVipLevel=accessoryVoApi:canRaid()
    if canRaid==0 then
        socketHelper:echallengeRaid(raidCallback)
    elseif canRaid==1 then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_vip_raid",{needVipLevel}),30)
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("elite_challenge_vip_raid",{needVipLevel}),nil,self.layerNum+1)
    elseif canRaid==2 then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6008"),30)
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage6008"),nil,self.layerNum+1)
    elseif canRaid==3 then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),30)
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("accessory_bag_full"),nil,self.layerNum+1)
    elseif canRaid==4 then
        local function buyEnergy()
            G_buyEnergy(self.layerNum+1)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
    end
end

function accessoryDialogTab2:refresh()
	if self and self.tv then
		if self.tv then
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
		end

        local leftNum=accessoryVoApi:getLeftECNum()
        local leftNumStr=getlocal("elite_challenge_attack_left",{leftNum})
        self.leftLb:setString(leftNumStr)

        local leftResetNum=accessoryVoApi:getLeftResetNum()
        local descStr=getlocal("elite_challenge_reset_num",{leftResetNum})
        self.descLb:setString(descStr)
		
        if leftResetNum>0 then
            self.resetBtn:setEnabled(true)
        else
            self.resetBtn:setEnabled(false)
        end

        if accessoryVoApi:canRaid()==5 then
            self.raidBtn:setEnabled(false)
        else
            self.raidBtn:setEnabled(true)
        end
	end
end

function accessoryDialogTab2:dispose()
    G_rp("public/acNewUI")
    G_rp("boatImage/newUI2/newUI_bjx")

    self.resetBtn=nil
    self.raidBtn=nil
    self.leftLb=nil
    self.descLb=nil
    self.sidx=nil

    self.layerNum=nil
    self.bgLayer=nil
end



