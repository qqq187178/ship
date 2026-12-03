
-- 王者之争 3v3 队伍列表界面 
trioWarTeamListSD=newSmallDialog:new()

function trioWarTeamListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function trioWarTeamListSD:initOtherParams(params)
end

function trioWarTeamListSD:disposeOther()

end

function trioWarTeamListSD:initContent()

    self.teamList = trioWarVoApi:getFormatTeamList()
    
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function trioWarTeamListSD:initLayer(layer)

    local headerSp = G_addScale9Sp(layer, ccp(self.conW/2,self.conH-5), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(508, 40), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=6, layerNum=self.layerNum, callFun=function()end})

    G_addWrapLb(headerSp, ccp(130, G_getH(headerSp)/2), getlocal("trioWar_teamNameWord"), G_getLS(20,16), 260,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(118,125,135)})
    G_addWrapLb(headerSp, ccp(340, G_getH(headerSp)/2), getlocal("narrowBattle_totalPower"), G_getLS(20,16), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(118,125,135)})
    G_addWrapLb(headerSp, ccp(460, G_getH(headerSp)/2), getlocal("alliance_scene_member_num"), G_getLS(20,16), 80,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(118,125,135)})

    local cellWidth = self.conW
    local cellHeight = 80
    local dataList = self.teamList
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then

                local function clickHandler()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if trioWarVoApi:checkSetTroop() == false then
                            G_showTipsDialog(getlocal("trioWar_prompt1"))
                            trioWarVoApi:showSetTroopDialog(self.layerNum+1)
                            do return end
                        end
                        trioWarVoApi:showTeamDialog(self.layerNum+1,cellData.teamId,self)
                    end
                end

                local bgSp = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "trioWar_cellBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=clickHandler})

                G_addWrapLb(bgSp, ccp(130, G_getH(bgSp)/2), cellData.name, G_getLS(20,16), 260,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

                G_addWrapLb(bgSp, ccp(340, G_getH(bgSp)/2), FormatNumber(cellData.power), G_getLS(20,16), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

                local personNum = 0
                if cellData.teamData then
                    personNum = #cellData.teamData
                end
                G_addWrapLb(bgSp, ccp(460, G_getH(bgSp)/2), getlocal("ac_redbagback_lb3",{personNum,trioWarVoApi:getCfg("members")}), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,G_getPy(headerSp)-G_getH(headerSp)-20),nil)
    listTv:setPosition(0,10)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


