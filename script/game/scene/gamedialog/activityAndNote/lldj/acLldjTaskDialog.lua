--[[
	任务
]]
acLldjTaskDialog = commonDialog:new(data)

function acLldjTaskDialog:new(data)
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    

    nc.data = data
    return nc
end

function acLldjTaskDialog:initTableView()
    G_ap("public/reactor/reactorImage")
    G_ap("public/daily_task_image_2016")
    --刷新页面
    self.refreshPageLis = function()
        self.isNeedRefresh = true
        self:initMain()
    end
    eventDispatcher:addEventListener("lldj.task.refresh", self.refreshPageLis)    

    G_addSp_noPlist(self.bgLayer, "public/lldj/lldj_task_banner.jpg",ccp(0, G_SH-80),{anchorCcp = ccp(0, 1), childNum=0})
    self:initMain()
end

function acLldjTaskDialog:dispose()
    G_rp("public/reactor/reactorImage")
    G_rp("public/daily_task_image_2016")
    eventDispatcher:removeEventListener("lldj.task.refresh", self.refreshPageLis)
end

function acLldjTaskDialog:initMain()
    self.panelLineBg:setVisible(false)

    self.taskInfo = acLldjVoApi:getVo():getTaskInfo() or {}
    
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)
    
    self:showTaskPage()
end

function acLldjTaskDialog:showTaskPage()
    self.taskInfo = acLldjVoApi:getVo():getTaskInfo() or {}

    self.isEnd = self.taskInfo.isEnd --任务是否结束
    local posY = G_SH-80
    local centerX = self.bgSize.width * 0.5

    local page = CCNode:create()
    page:setAnchorPoint(ccp(0.5, 0))
    page:setContentSize(CCSizeMake(self.bgSize.width, posY))
    page:setPosition( centerX, 0 )
    self.panel:addChild(page,9)
    --banner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/lldj/lldj_task_banner.jpg", ccp(centerX, posY), {anchorCcp=ccp(0.5,1), childNum=1})

    --倒计时
    self.leftTime = {}
    local timeNode = CCNode:create()
    page:addChild(timeNode)
    timeNode:setPosition(centerX, posY - 7)

    self.leftTime.title = G_addLb(timeNode, ccp(0, 0),
        "", G_getLS(20, 17),{ anchorCcp = ccp(1, 1)})
    self.leftTime.time = G_addLb(timeNode, ccp(5, 0),
        "", G_getLS(22, 17),{ fColor =G_ColorOrange2, anchorCcp = ccp(0, 1)})

    self:refreshTime()

    --提示
    local function showRuleInfo()
        G_showInfoTips(self.layerNum, 3, "lldj_task_i_")
    end
    local tipBtn, tipMenu = G_createBotton(bannerSp,ccp( G_getW(bannerSp) - 25, G_getH(bannerSp) - 25 ),nil,"new_info_btn.png","new_info_btn.png","new_info_btn.png",showRuleInfo,1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 1))

    --进度条
    local proAddX=-15
    local progressY = G_getH(bannerSp)*0.5+5
    AddProgramTimer(bannerSp, ccp( G_getW(bannerSp)*0.5+25+proAddX, progressY), 10, 12, nil, "acLldj_task_proBkg.png","acLldj_task_pro.png", 11, 1)
    local timerSprite = tolua.cast(bannerSp:getChildByTag(10), "CCProgressTimer")
    timerSprite:setPercentage(self.taskInfo.percent)

    -- local preCfg = acLldjVoApi:getVo():getPreviewCfg()
    -- local function clickRankReward()
    --     if preCfg then
    --         local curTid = acLldjVoApi:getCurrentTheme().selectThemeIdx
    --         local preCfg = acLldjVoApi:getVo():getPreviewCfg(curTid)
    --         local infoList = preCfg.pmr[curTid]

    --         acLldjVoApi:openRankPreview(self.layerNum + 1, infoList, 1)
    --     end
    -- end
    -- local rankRewardBtn = G_createBotton(bannerSp,ccp( G_getW(bannerSp)-50, 40 ),nil,
    --                     "acLldj_main_btn_reward.png","acLldj_main_btn_reward.png","acLldj_main_btn_reward.png",clickRankReward, 
    --                     1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 0))
    -- G_addLb(rankRewardBtn, ccp(G_getW(rankRewardBtn, true)* 0.5, -10),
    --     getlocal("arena_rankReward"), G_getLS(20, 17),{ anchorCcp = ccp(0.5, 0)})


    --进度条上的进度
    local spaceX = 105
    local txtBeginX = 10 + G_getPx(timerSprite) - G_getW(timerSprite) * 0.5+proAddX
    local jdInfo = self.taskInfo.jdInfo
    for i =1, 6 do
        local boxInfo = jdInfo[i]
        local fColor = nil
        local txtX = txtBeginX + (i - 1) * spaceX
        local targetPos = ccp(txtX, progressY + 2.5 )

        --进度条上的箱子
        local boxPic="daily_active_box_"..(i-1)..".png"
        if i==1 then
            boxPic="daily_active_box_1.png"
        end
        local rewardList = FormatItem(boxInfo.r, true, true)

        local boxSp = G_addSp(bannerSp, ccp(txtX + 5, progressY ), boxPic, {childNum=8, anchorCcp = ccp(0.5, 0.5), layerNum = self.layerNum, callFun = function()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)  

                if self.isEnd then 
                    acLldjVoApi:openAcRewardPreview(self.layerNum + 1, rewardList)
                    return
                end

                if boxInfo.status == 1 then --点击去领取
                    acLldjVoApi:taskreward(i ,function()
                        --刷新下页面
                        eventDispatcher:dispatchEvent("lldj.task.refresh", nil) --任务页面
                        eventDispatcher:dispatchEvent("lldj.main.refresh", nil) --刷新主界面
                    end)
                else 
                    acLldjVoApi:openAcRewardPreview(self.layerNum + 1, rewardList)
                end
        end})

        local numLb=GetBMLabel(boxInfo.mb,G_FontAlliance,25)
        numLb:setPosition(ccp(txtX + 5, progressY - 50))
        bannerSp:addChild(numLb,4)
        numLb:setScale(0.23)

        --0没完成， 1已经完成 2已经领取
        if boxInfo.status == 2 then --开
            local hasGetSp = CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
            hasGetSp:setPosition(ccp(boxSp:getContentSize().width-25,25))
            boxSp:addChild(hasGetSp,1)
        end

        if i == 6 or (boxInfo.zs and boxInfo.zs == 1) then --加一个气泡 显示奖励
            local bubbleSp = G_addSp(boxSp, ccp(G_getW(boxSp) * 0.35, G_getH(boxSp) * 0.8 ), "lldj_task_boxTip.png", {anchorCcp = ccp(0.5, 0)})
            --加一个奖励上去
            local showItem = rewardList[1]
            G_addItem(bubbleSp, self.layerNum, ccp(G_getW(bubbleSp) * 0.5, G_getH(bubbleSp) * 0.5 + 6), G_getW(bubbleSp) * 0.7, rewardList[1], {anchorCcp=ccp(0.5,0.5), touchNum=4})
        -- elseif  then --加一个气泡 显示折扣券
        --     local bubbleSp = G_addSp(boxSp, ccp(G_getW(boxSp) * 0.35, G_getH(boxSp) * 0.8 ), "lldj_task_boxTip.png", {anchorCcp = ccp(0.5, 0)})
        --     G_addSp(bubbleSp,ccp(G_getW(bubbleSp) * 0.5, G_getH(bubbleSp) * 0.5 + 6),"lldj_super_gift_icon.png", { scale = 0.35,  anchorCcp = ccp(0.5, 0.5)} )       
        end

        if boxInfo.status == 1 and not self.isEnd then --可领取，特效显示加轻微摇晃
            G_addShake(boxSp)
        end
    end

    --积分的图标
    local scoreSp = G_addSp(bannerSp, ccp(10, 20), "acLldj_task_icon.png", {childNum =11, anchorCcp = ccp(0, 0.5), scale=0.4})
    G_addLb(bannerSp, ccp( 60, 20), self.taskInfo.point, 22,{ anchorCcp = ccp(0, 0.5)})

    --一个固定的推荐任务
    posY = posY - G_getH(bannerSp)
    local recTitleSp = G_addSp(page, ccp(centerX, posY), "reactor_headerBg.png",{ anchorCcp=ccp(0.5, 1)})
    G_addLb(recTitleSp, getCenterPoint(recTitleSp),getlocal("lldj_task_recTitle"), G_getLS(22, 18),{ anchorCcp = ccp(0.5, 0.5)})
    posY = posY - G_getH(recTitleSp) - 7

    local data = self.taskInfo.recommend --数据
    local recSp = self:createTaskItem(page,ccp(centerX, posY), data, ccp(0.5, 1))

    --系统任务
    posY = posY - G_getH(recSp) - 7
    local taskTitleSp = G_addSp(page, ccp(centerX, posY), "reactor_headerBg.png",{ anchorCcp=ccp(0.5, 1)})
    G_addLb(taskTitleSp, getCenterPoint(taskTitleSp),getlocal("lldj_task_sysTitle"), G_getLS(22, 18),{ anchorCcp = ccp(0.5, 0.5)})

    local cellNum = #self.taskInfo.taskList
    --创建列表
    local tvWidth = self.bgSize.width
    local tvHeight = posY - G_getH(taskTitleSp) - 3
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake( tvWidth, 140) 
    self.taskTv = G_createTableView(tvSize, cellNum, cellSize, handler(self,self.taskTableCellAtIndex))
    self.taskTv:setAnchorPoint(ccp(0, 0))
    self.taskTv:setPosition(0, 1)
    self.taskTv:setMaxDisToBottomOrTop(0)
    self.taskTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    page:addChild(self.taskTv)

    return page
end

function acLldjTaskDialog:taskTableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx + 1
    local data = self.taskInfo.taskList[index] --数据
    self:createTaskItem(cell,ccp(cSize.width * 0.5, cSize.height* 0.5), data, anchorCcp)
end

function acLldjTaskDialog:createTaskItem(parent, pos, data, anchorCcp)

    anchorCcp = anchorCcp or ccp(0.5, 0.5)
    local bg = G_addScale9Sp(parent, pos, "acLldj_task_cellBkg.png", CCRect(1, 29, 1, 1), CCSizeMake(623, 135), {anchorCcp=anchorCcp, opacity=0} )   
    local bkgSp2=G_addSp(bg, ccp(0,0), "acLldj_task_cellBkg.png",{ anchorCcp=ccp(0,0), childNum=0})
    bkgSp2:setScaleY(1.35)

    local starY = G_getH(bg) - 12
    G_addSp(bg, ccp(80, starY), "acLldj_task_titleBkg.png",{ anchorCcp=ccp(0,0.5)})
    --推荐星级
    local starLb = G_addLb(bg, ccp(100, starY) ,getlocal("lldj_task_recStar"), G_getLS(20, 16),{ anchorCcp = ccp(0, 0.5)})
    --五个小星星
    local starSpX = G_getPx(starLb) + G_getW(starLb) + 3
    local xj = data.xj or 0 --推荐星级
    local scale=0.6
    for i = 1, 5 do
        local starPos = ccp(starSpX, starY)
        local starBg =G_addSp(bg, starPos, "starIconEmpty.png",{ anchorCcp=ccp(0, 0.5), scale=scale})
        if i <= xj then
            --黄色星星
            G_addSp(starBg, ccp(G_getW(starBg) * 0.5, G_getH(starBg) * 0.5 + 2) , "StarIcon.png",{scale = scale+0.1, anchorCcp=ccp(0.5, 0.5)})
        end
        starSpX = starSpX + G_getW(starBg)*scale + 5
    end

    --图标
    local iconX = 50
    local iconY = G_getH(bg) * 0.5
    local picName = "lldj_task_" .. data.zt .. ".png"
    local iconSp = G_addSp(bg, ccp(iconX,iconY ), picName,{ anchorCcp=ccp(0.5, 0.5)})

    --描述
    iconX = iconX + G_getW(iconSp) * 0.5 + 10
    local desKey = "lldj_task_item_" .. data.key
    local desStr = getlocal(desKey, {data.count, data.num} )

    local color = { G_ColorWhite, G_ColorGreen, G_ColorWhite, G_ColorGreen, nil }
    G_addRichLabel(bg, ccp(iconX, 80), desStr, {anchorCcp = ccp(0, 0.5), color = color, fw = G_getW(bg) * 0.6, ft = G_getLS(20, 16), kAlignment = kCCTextAlignmentLeft})
    -- G_setP(taskLb, ccp(iconX, 50))

    -- local iconSize = 40
    -- --积分
    -- local bgSp = G_addSp(bg, ccp(iconX, 25 ),"Icon_BG.png", {anchorCcp = ccp(0, 0.5)} )
    -- G_addSp(bgSp, getCenterPoint(bgSp), "Icon_BG.png",{ scale = 0.5, anchorCcp=ccp(0.5, 0.5)})
    -- local scale = iconSize/ G_getW(bgSp)
    -- bgSp:setScale(scale)
    -- --数量
    -- local scoreNum = "x" .. data.point
    -- G_addLb(bgSp, ccp(bgSp:getContentSize().width-5,2) , scoreNum, 16,{ scale = 1/scale, anchorCcp = ccp(1,0)})

    -- iconX = iconX + G_getW(bgSp, true) + 10

    local iconSize = 40
    --显示奖励
    local rewardlist = FormatItem(data.r, true, true)
    for kkk, vvv in ipairs(rewardlist) do
        G_addItem(bg, self.layerNum, ccp(iconX, 26), iconSize, vvv, {anchorCcp=ccp(0,0.5), touchNum=4, isShowNum=true, numSize=16})

        iconX = iconX + iconSize + 10
    end

    --进度描述
    local proStr = getlocal("lldj_task_item_progress", {data.curTaskId-1, data.totalTaskNum})
    G_addLb(bg, ccp(G_getW(bg) - 75, G_getH(bg) - 35), proStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- local btnScale = 1
    -- local pic1 = "newUI_btn5.png"
    -- if data.status == 2 then --已领取
    --     btnScale = 2
    -- end

    --按钮
    local function clickCall()
        if self.isEnd then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_task_taskEnd2"), 28, nil, nil,nil, nil,nil, self.layerNum + 2)
            return
        end
        if data.status == 0 then --前往
            if data.key == "lt1" or data.key == "lt2" or data.key == "lt3" then --打开布阵
                --打开竞技场
                if self.data then 
                    if self.data.clickZhanCall and type(self.data.clickZhanCall) == "function" then 
                        local status = self.data.clickZhanCall()
                        -- if status and status == 1 then --进入挑战列表，需要打开布阵
                        --     if not acLldjVoApi:getVo():isRankOpen() then 
                        --         smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        --             getlocal("lldj_chal_time_limit"), 28)
                        --         return
                        --     end         
                        --     acLldjVoApi:openSetTroopsDialog(self.layerNum + 1)
                        -- end
                    end
                end
                --打开布阵
                self:close()
            elseif data.key == "lt4" then --买特惠礼包
                self:close()
                if not acLldjVoApi:getVo():isRankOpen() then 
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        getlocal("lldj_chal_time_limit"), 28)
                    return
                end              
                acLldjVoApi:openSuperGiftDialog(self.layerNum + 1)
            end
        end
    end
  
    -- local btn = G_createBotton(bg,ccp( G_getW(bg) - 75, 16 ),nil,pic1,pic1,pic1,clickCall, 
    --         btnScale, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 0))

    local btnStr=self.isEnd and getlocal("serverwarteam_all_end") or getlocal("activity_heartOfIron_goto")
    if data.status==2 then
        btnStr=getlocal("activity_jinjiezhuangbei_2")
    end
    local btn=G_addBtn(bg, self.layerNum, ccp(G_getW(bg) - 75, 10), btnStr, "newUI_btn5.png", "newUI_btn5.png", clickCall, {anchorCcp=ccp(0.5,0), scale=0.8})
    btn:setEnabled(self.isEnd==false)
    if data.status==2 then
        btn:setEnabled(false)
    end
    -- if self.isEnd then 
    --     local graySp = GraySprite:createWithSpriteFrameName(pic1)
    --     graySp:setPosition(getCenterPoint(btn))
    --     btn:addChild(graySp)
    -- end

    -- --按钮上的文字
    -- local btnShowStr = getlocal("jumpButton")
    -- if data.status == 0 then --按钮状态: 0:前往, 1：未完成,2:已领取

    -- elseif data.status == 1 then 
    --     btnShowStr = getlocal("local_war_incomplete")  
    -- elseif data.status == 2 then 
    --     btnShowStr = getlocal("activity_hadReward")
    --     --加一个灰色的图
    --     local graySp = GraySprite:createWithSpriteFrameName(pic1)
    --     btn:addChild(graySp)
    --     graySp:setPosition(getCenterPoint(btn))       
    -- end
    -- G_addLb(btn, getCenterPoint(btn), btnShowStr, G_getLS(25, 17),{ scale = 1/btnScale, childNum = 2, bold = true, anchorCcp = ccp(0.5, 0.5)})

    return bg
end


--任务的倒计时
function acLldjTaskDialog:refreshTime()
    if self.leftTime and self.leftTime.title and self.leftTime.time then
        local timeTitle, timeStr = acLldjVoApi:getVo():getTaskLeftTime()
        if not tolua.isnull(self.leftTime.title) then
            if timeStr then 
                self.leftTime.title:setString(timeTitle)
            else
                self.leftTime.title:setString(timeTitle)
                self.leftTime.title:setAnchorPoint(ccp(0.5, 1))
                self.leftTime.title:setPositionX(0)
            end
        end
        if not tolua.isnull(self.leftTime.time) then
            if timeStr then 
                self.leftTime.time:setString(timeStr)
            else 
                self.leftTime.time:setVisible(false)
            end
        end
    end 

    if self.rankLeftTime and not tolua.isnull(self.rankLeftTime) then
        --排行榜倒计时
        local timeStr = acLldjVoApi:getVo():getTaskRankTime()
        self.rankLeftTime:setString(timeStr)
    end
end

function acLldjTaskDialog:tick()
    self:refreshTime()
end

return acLldjTaskDialog