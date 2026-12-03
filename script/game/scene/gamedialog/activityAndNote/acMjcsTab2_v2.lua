-- 名将成双第二个页签 （任务 + 充值）
acMjcsTab2_v2={
}

function acMjcsTab2_v2:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum

    spriteController:addPlist("public/platWar/platWarImage.plist")
    spriteController:addTexture("public/platWar/platWarImage.pvr.ccz")
    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    return nc;
end

function acMjcsTab2_v2:init( parent )
	self.bgLayer=CCLayer:create()
    self.parent=parent

    local vo = acMjcsVoApi:getAcVo()
    local sy = G_SH - 160

    local bannerPic = "public/acMjcs/ac_mjcs_banner_tab2.jpg"
    if vo.version == 3 then
        bannerPic = "public/acMjcs/ac_mjcs_banner_tab2_v3.jpg"
    end
    if vo.version == 4 then
        bannerPic = "public/acMjcs/ac_mjcs_bannerBkg_v4.jpg"
    end
    if vo.version == 5 then
        bannerPic = "public/acMjcs/ac_mjcs_bannerBkg_v4.jpg"
    end
    if vo.version and vo.version >= 6 and vo.version <= 9 then
        bannerPic = "public/acMjcs/ac_mjcs_bannerBkg_v6.jpg"
    end
    if vo.version >= 10 and vo.version <= 33 then
        bannerPic = "public/acMjcs/ac_mjcs_bannerBkg_v7.jpg"
    end
    -- if vo.version >= 12 and vo.version <= 13 then
    --     bannerPic = "public/acMjcs/ac_mjcs_bannerBkg_v8.jpg"
    -- end
    -- banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = G_addSp_noPlist(self.bgLayer, bannerPic, ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if vo.version and vo.version >= 4 then
        G_addSp(bkg, ccp(150, 0), "ac_mjcs_hero_1_v"..vo.version..".png", {anchorCcp=ccp(0.5, 0)})
        if vo.version >= 4 and vo.version <= 5 then
            G_addSp(bkg, ccp(620, 100), "ac_mjcs_num_line_v4.png", {anchorCcp=ccp(1, 0.5)})
        elseif vo.version >= 6 and vo.version <= 9 then
            G_addSp(bkg, ccp(620, 100), "ac_mjcs_num_line_v6.png", {anchorCcp=ccp(1, 0.5)})
        elseif vo.version >= 10 and vo.version <= 33 then
            G_addSp(bkg, ccp(610, 142), "ac_mjcs_num_line_v7.png", {anchorCcp=ccp(1, 0.5)})
        end
    end

    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

	-- 活动时间
    local fontSize = G_getLS(20, 18)
    local timeStrLb = G_addWrapLb(bkg, ccp(bkgW/4*3, bkgH-10), getlocal("activity_timeLabel"), fontSize, bkgW/2, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(bkg, ccp(timeStrLb:getPositionX(), timeStrLb:getPositionY() - G_getH(timeStrLb) - 5), acMjcsVoApi:getTimeStr(), fontSize, G_VisibleSizeWidth/2, {anchorCcp=ccp(0.5, 1), lbType="center"})
	-- i
	G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 10, timeStrLb:getPositionY() - G_getH(timeStrLb)), 2, "activity_mjcs_tab2_v2_info", {childNum=5, anchorCcp=ccp(1, 0.5)})

    -- 直购返利描述
    local topDescLb = G_addLb(bkg, ccp(305, G_getH(bkg) - 100), getlocal("activity_mjcs_tab2_v2_lb2"), G_getLS(26, 22), {anchorCcp=ccp(0,0), childNum=2, fColor=ccc3(237, 224, 198)})
    local valueSpY = topDescLb:getPositionY() - 48
    if vo.version >= 10 then
        topDescLb:setColor(ccc3(70, 82, 110))
        topDescLb:setPositionY(G_getH(bkg) - 150)
        valueSpY = topDescLb:getPositionY() - 60
    end
    -- 返利值
    if vo.acCfg.chargeRate then
        local num = vo.acCfg.chargeRate * 100
        local spPic = "vipDaily_number_"
        local sx = 360
        local len = string.len(num)
        for i=1,len do
            local scaleValue = 1.5
            local picStr=spPic..string.sub(num, i, i)..".png"
            local sp2=G_addSp(bkg, ccp(sx,valueSpY), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
            sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
        end
        G_addSp(bkg, ccp(sx,valueSpY), spPic.."10.png", {anchorCcp=ccp(0, 0.5)})
    end

	-- 任务列表
    self:refreshTaskList()
    self.cellNum = acMjcsVoApi:taskListNum()
    self.cellHeight = 180
    self.tvWidth = G_VisibleSizeWidth-20
    self.tvHeight = G_VisibleSizeHeight - 160 - G_getH(bkg) - 30

    local pos = ccp(10,20)
    local function nilFunc( ... )
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(pos)
    self.bgLayer:addChild(self.tv)

    --以下代码处理上下遮挡层
    local function forbidClick()
   
    end
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    local topY
    local topHeight
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        topY=tvY+self.tv:getViewSize().height
        topHeight=G_VisibleSizeHeight-topY
    else
        topHeight=0
        topY=0
    end
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
    self.topforbidSp:setPosition(0,topY)
    self.bgLayer:addChild(self.topforbidSp)

    self:resetForbidLayer()
    self.topforbidSp:setVisible(false)

	return self.bgLayer
end

function acMjcsTab2_v2:resetForbidLayer()
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
   else
     -- 如果没有self.tv 将遮罩移出屏幕外防止干扰
     if self.topforbidSp then
        self.topforbidSp:setPosition(ccp(9999,0))
     end
   end
end

function acMjcsTab2_v2:refreshTaskList()
    self.tasks=acMjcsVoApi:getSortTaskList()
end
    
function acMjcsTab2_v2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 数据
        local vo = acMjcsVoApi:getAcVo()
        local task = self.tasks[idx+1] -- 任务配置
        local tid=task.id
        local info = vo.task[tid] -- 任务的后端数据
        local maxNum -- 完成一次任务需要的进度
        if task.type ~= "jd" then
            maxNum=task.d1
        else
            maxNum=task.d2
        end
        local curNum = math.min(info[1] or 0, maxNum) -- 任务当前进度
        local taskRwardList_common, taskRwardList_charge = acMjcsVoApi:taskList(tid) -- 任务奖励（普通奖励 充值奖励）
        local fontSize = G_getLS(22,18)
        local freeWidth = 156
        local commonState = acMjcsVoApi:commonState(tid) -- 普通奖励状态
        local chargeState = acMjcsVoApi:chargeState(tid) -- 充值奖励状态
        local price = task.charge
        local moneyNum = G_getMoney_ac(price)
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType = payCfg.moneyType[GetMoneyName()]
        local getGoldNum=G_getGold_ac(price)

        -- 背景

        local bgstr = "ac_mjcs_cellBkg_v2.png"
        if vo.version == 4 then
            bgstr = "ac_mjcs_cellBkg_v4.png"
        end
        if vo.version == 6 then
            bgstr = "ac_mjcs_cellBkg_v6.png"
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(580,81,1,1), function () end)
        backSprie:setContentSize(CCSizeMake(self.tvWidth-10, 170))
        backSprie:setPosition(ccp(5, 5))
        backSprie:setAnchorPoint(ccp(0, 0))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(backSprie)
        if vo.version == 6 then
            G_addSp(backSprie, ccp(150, 55), "ac_mjcs_cellBkg_line_v6.png", {anchorCcp=ccp(0.5, 0.5)})
        end

        -- 任务名字
        local taskName = ""
        if task.type == "jd" then -- 将领升级的任务
            local heroId = task.d1 -- 将领ID
            local heroName = heroVoApi:getHeroName(heroId)
            local heroNeedLv = task.d2 -- 需要的等级
            local heroCurLv = 0
            local heroVo=heroVoApi:getHeroByHid(heroId)
            if heroVo then
                heroCurLv = heroVo.level
            end
            taskName=G_getTaskName(task.type,{heroName, heroNeedLv, heroCurLv})
        else
            taskName=G_getTaskName(task.type,{FormatNumber(math.min(task.d1, curNum)),FormatNumber(maxNum)})
        end

        if tonumber(getGoldNum)>0 then
            taskName = taskName..getlocal("activity_mjcs_tab2_v2_lb4", {getGoldNum})
        end

        local taskNameLb = GetTTFLabelWrap(taskName, fontSize, CCSizeMake(G_getW(backSprie) - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        taskNameLb:setPosition(10, self.cellHeight - 19)
        taskNameLb:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(taskNameLb, 2)

        local lbY =  G_getH(backSprie) - 35
        -- 免费获得
        G_addWrapLb(backSprie, ccp(freeWidth/2, lbY), getlocal("activity_mjcs_tab2_v2_lb1"), fontSize, freeWidth - 10, {anchorCcp=ccp(0.5, 1), lbType="center", fColor=ccc3(190, 213, 225)})

        -- {1}元直购礼包
        G_addWrapLb(backSprie, ccp(freeWidth + 20, lbY), getlocal("activity_mjcs_tab2_v2_lb3", {moneyNum}), fontSize, G_getW(backSprie) - freeWidth - 10, {anchorCcp=ccp(0, 1), lbType="left", fColor=G_ColorYellow})

        -- 奖励展示
        
        for i = 1, #taskRwardList_common do
            if taskRwardList_common[i] then
                local canTouch = false
                if (commonState == 0 or commonState == 2) and taskRwardList_common[i].type ~= "h" then
                    canTouch = true
                end
                local function iconTouch()
                    if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        if commonState == 1 then
                            local function callBack(reward)
                                self:updateUI()
                
                                G_dadian2("ac_mjcs_reward_3_v2_"..tid, 1) -- 任务打点
                                -- 此处加弹板
                                if reward then
                                    G_showRewardTip(reward, true)
                                end
                            end
                            local type = 3
                            acMjcsVoApi:socketMjcsTask(type,callBack,tid)
                        else
                            if taskRwardList_common[i].type == "h" then
                                propInfoDialog:create(sceneGame,taskRwardList_common[i],self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
                            end
                        end
                        return true
                    else
                        return false
                    end
                end                  
                local icon, iconScale = G_getItemIcon(taskRwardList_common[i], 80, canTouch, self.layerNum, iconTouch)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 0))
                icon:setPosition(ccp(freeWidth/2, 23))
                backSprie:addChild(icon, 1)
                if icon ~= nil then
                    if commonState == 1 then
                        G_addRectFlicker(icon,1.1/iconScale,1.1/iconScale)
                    elseif commonState == 2 then -- 加个已领取的对勾
                        G_removeFlicker(icon)
                        G_addSp(icon, ccp(G_getW(icon) - 2, 0), "alien_stone_check_flag.png", {anchorCcp=ccp(1, 0), childNum=2})
                    else
                        G_removeFlicker(icon)
                    end
                end
                if taskRwardList_common[i].type=="p" and canTouch then
                    G_showPropDetail2(taskRwardList_common[i].key,icon,nil,nil,self.layerNum,nil,-326)
                end
                
                local numLabel = GetTTFLabel("x"..FormatNumber(taskRwardList_common[i].num), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
                icon:addChild(numLabel, 1)
            end
        end

        for j = 1, #taskRwardList_charge do
            if taskRwardList_charge[j] then
                local function callFun()
					propInfoDialog:create(sceneGame,taskRwardList_charge[j],self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
					return false
                end                  
                local icon, iconScale = G_getItemIcon(taskRwardList_charge[j], 80, true, self.layerNum, callFun)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 0))
                icon:setPosition(ccp(freeWidth + 60 + (j - 1) * 100, 23))
                backSprie:addChild(icon, 1)
                if taskRwardList_charge[j].type=="p" then
                    G_showPropDetail2(taskRwardList_charge[j].key,icon,nil,nil,self.layerNum,nil,-326)
                end
                
                local numLabel = GetTTFLabel("x"..FormatNumber(taskRwardList_charge[j].num), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
                icon:addChild(numLabel, 1)
            end
        end

        -- 充值按钮 0 不能充值 1 可以充值但是没充值 2 充值了没领奖 3 领完奖了
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if chargeState == 0 then
            btnStr=getlocal("ac_zjzb_lb8")
        elseif chargeState == 2 then -- 领取
            btnStr = getlocal("daily_scene_get")
        elseif chargeState == 3 then -- 已领取
            btnStr = getlocal("activity_hadReward")
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            if chargeState == 0 then
                G_goToDialog(task.type, self.layerNum + 1, true)
            elseif chargeState == 1 then
                local parStr=(zgmatchCfg.mjcs+price-1)
                parStr=parStr.."_"..tid
                -- if self.parent then
                --     self.parent:close() 
                -- end
                if G_curPlatName()=="0" then
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    socketHelper:mjcs_zgtest(parStr, callBack)
                else
                    G_goZeroPay(price,parStr,self.layerNum)
                    G_closeAllCommonDialog()
                end
            elseif chargeState == 2 then
                local function callBack()
                    self:updateUI()
                end
                acMjcsVoApi:getZgReward(tid, callBack)
            end

        end
        local btnItem
        if chargeState == 2 then -- 领取
            btnItem = GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png", listBtnCallback, nil, " ", fontSize)
        else
            btnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png", listBtnCallback, nil, " ", fontSize)
        end
        btnItem:setScale(0.8)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(530, 65))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(btnMenu)
        if chargeState == 3 then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end
        
        -- 按钮文字
        local btnLabel = GetTTFLabel(btnStr, G_getLS(22,18))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnMenu:getPositionX(), btnMenu:getPositionY())
        backSprie:addChild(btnLabel, 2)

        return cell
    end
end

function acMjcsTab2_v2:tick()
-- 	if tolua.cast(self.acTimeLb,"CCLabelTTF") then
--     	self.acTimeLb:setString(acMjcsVoApi:getTimeStr())
--     end
end

function acMjcsTab2_v2:updateUI()
    if G_checkCanRrefreshAfterRequest(self.parent) == false then
        do return end
    end
    self:refreshTaskList()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab2Reward(),2)
end

function acMjcsTab2_v2:dispose( )
    self.layerNum = nil
    self.bgLayer = nil
    self.tv = nil
    spriteController:removePlist("public/platWar/platWarImage.plist")
    spriteController:removeTexture("public/platWar/platWarImage.pvr.ccz")
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end