
-- 仿生聚能炉 奖励预览
acFsjnlTaskLvRwdSD=newSmallDialog:new()

function acFsjnlTaskLvRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFsjnlTaskLvRwdSD:dispose()
end

-- 关闭之前判断是否有回调处理
function acFsjnlTaskLvRwdSD:closeNew()
    if self.operateFlag and self.operateCallBack then
        self.operateCallBack()
    end
    self:close()
end

function acFsjnlTaskLvRwdSD:initOtherParams(params)
    if params and params.taskIdx then
        self.taskIdx = params.taskIdx
    end
    if params and params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acFsjnlTaskLvRwdSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acFsjnlTaskLvRwdSD:initLayer(layer)
    local dataList = acFsjnlVoApi:getCfg("dtask")[self.taskIdx]
    local cellNum = #dataList
    local cellHeight = 155
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), "acFsjnl_titleBg_2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})
                G_addWrapLb(titleBgSp, ccp(15,G_getH(titleBgSp)/2), G_LV()..cellIdx, 24, 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                local rwdTb = FormatItem(cellData.r, nil, true)
                local rowNum = 4
                local posXTb = G_getIconSequencePosx(1, 90, 20, rowNum)
                for k, v in pairs(rwdTb) do
                    G_addItem(bgSp, self.layerNum, ccp(posXTb[k],60), 80, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                end

                local function clickBtnHandler()
                    if checkTvScroll() == false then
                        do return end
                    end
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if acFsjnlVoApi:checkIsDisplayStatus() == true then
                        G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
                        do return end
                    end
                    local function rCallBack()
                        G_showLoginLoading()
                        local recordPoint = listTv:getRecordPoint()
                        listTv:reloadData()
                        listTv:recoverToRecordPoint(recordPoint)
                        self.operateFlag = true
                        G_cancleLoginLoading()
                    end
                    acFsjnlVoApi:requestTaskRwd(rCallBack,cellData.key,cellIdx)
                end
                local btnPic = "newUI_btn5.png"
                local btnStr = getlocal("acFsjnl_taskNotGet")
                local taskStatus = acFsjnlVoApi:getTaskStatus(self.taskIdx, cellIdx)
                local clickFlag = false
                if taskStatus == 1 then
                    btnPic = "newUI_btn6.png"
                    btnStr = getlocal("daily_scene_get")
                    clickFlag = true
                elseif taskStatus == 2 then
                    btnStr = getlocal("activity_hadReward")
                end
                local btnItem = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-5, 60), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=3, scale=0.8, fsize=G_getLS(20,16)/0.8})
                btnItem:setEnabled(clickFlag)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


