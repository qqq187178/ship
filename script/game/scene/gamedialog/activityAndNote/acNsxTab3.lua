acNsxTab3=commonDialog:new()

function acNsxTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acNsxTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nsx then
            acNsxVoApi:updateData(sData.data.nsx) 
            self:initTableView()
        end
    end
    socketHelper:nsx_rank(realSwitchSubTab)
    
    return self.bgLayer
end

function acNsxTab3:initTableView()
    local vo=acNsxVoApi:getAcVo()

    --刷新事件监听
    local function refreshListener(event,data)
        if acNsxTab3:checkCanRefresh() == true then
            self:updateUI()
        end
    end
    self.refreshListener=refreshListener
    --eventDispatcher:addEventListener("nsx.tab3.refresh",refreshListener)

    -- info  活动Banner 时间和弹出信息
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if vo.appear == 1 then
        self.tab3Banner =CCSprite:create("public/acNsx/acNsxTiny/acNsx_banner.jpg")
    else
        self.tab3Banner =CCSprite:create("public/acNsx/acNsxC2/acNsx_c2_tab3_banner.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.tab3Banner:setAnchorPoint(ccp(1,1))
    self.tab3Banner:setPosition(G_SW,G_SH-150)
    self.tab3Banner:setScale(G_SW/self.tab3Banner:getContentSize().width)
    self.bgLayer:addChild(self.tab3Banner)

    local timeLb1,timeLb2 =G_addAcTime(self.tab3Banner, vo.acEt-86400, vo.acEt, ccp(G_getW(self.tab3Banner)/2, G_getH(self.tab3Banner) - 5), {anchorCcp=ccp(0.5,1), type=2, fsize=22, fColor=G_subTitleColor})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    local infoLable = "ac_nsx_info"
    if vo.appear and vo.appear > 1 then
        infoLable = "ac_nsx_c"..vo.appear.."_info"
    end
    local infoParamTb = {{nil},{nil},{nil},{nil},{vo.acCfg.rankLimit}}
    local infonum = 7
    if base.harmonyversion==1 then
        infonum = 7
        infoLable = "sh_ac_nsx_c"..vo.appear.."_info"
        infoParamTb = {{nil},{"小道具箱"},{nil},{nil},{vo.acCfg.rankLimit}}
    end
    G_addInfoBtn(self.tab3Banner, self.layerNum+2, ccp(G_SW - 35, G_getH(self.tab3Banner)-30), infonum, infoLable,{touchNum=15, scale=1,paramTb=infoParamTb})
    local descStr1 = getlocal("ac_nsx_lb15",{vo.acCfg.rankLimit})
    local descStr2 = getlocal("ac_nsx_lb16",{vo.acCfg.rankList[#vo.acCfg.rankList].rank[2]})
    if vo.appear and vo.appear > 1 then
        descStr1 = getlocal("ac_nsx_c"..vo.appear.."_lb15",{vo.acCfg.rankLimit})
        descStr2 = getlocal("ac_nsx_c"..vo.appear.."_lb16",{vo.acCfg.rankList[#vo.acCfg.rankList].rank[2]})
    end
    G_addLb(self.tab3Banner, ccp(G_getW(self.tab3Banner), G_getH(self.tab3Banner)/2+5), descStr1, G_getLS(25,16), {anchorCcp=ccp(1,0)})
    G_addLb(self.tab3Banner, ccp(G_getW(self.tab3Banner), G_getH(self.tab3Banner)/2-5), descStr2, G_getLS(25,16), {anchorCcp=ccp(1,1)})

    --G_addSp(self.tab3Banner, ccp(G_getW(self.tab3Banner)-110, 30), "acNsx_icon_p2.png", {anchorCcp=ccp(1,0.5), scale=0.6})
    local rankItem = FormatItem(vo.acCfg.rankProp,nil,true)[1]
    rankItem.num = vo.nsx_p2
    self.rankIcon = G_addItem(self.tab3Banner, self.layerNum+5, ccp(G_getW(self.tab3Banner)-110, 30), 60, rankItem, {anchorCcp=ccp(1,0.5), touchNum=2, isShowNum=false})
    G_addLb(self.tab3Banner, ccp(G_getW(self.tab3Banner)-90, 30), getlocal("alliance_email_content93",{vo.nsx_p2}), G_getLS(25,16), {anchorCcp=ccp(0,0.5),tag=209})

    self.rankX=40
    self.userIDX=180
    self.rankPropX=G_getW(self.tab3Banner)/2+50
    self.rewardX=G_getW(self.tab3Banner)-100
    G_addLb(self.tab3Banner, ccp(self.rankX, -5), getlocal("rank"), G_getLS(25,16), {anchorCcp=ccp(0.5,1),fColor=G_subTitleColor})
    G_addLb(self.tab3Banner, ccp(self.userIDX, -5), getlocal("heroTrial_help_title1"), G_getLS(25,16), {anchorCcp=ccp(0.5,1),fColor=G_subTitleColor})
    local itemNameStr = getlocal("ac_nsx_item_name_p2")
    if vo.appear and vo.appear >= 2 then
        itemNameStr = getlocal("ac_nsx_c"..vo.appear.."_item_name_p2")
    end
    G_addLb(self.tab3Banner, ccp(self.rankPropX, -5), itemNameStr, G_getLS(25,16), {anchorCcp=ccp(0.5,1),fColor=G_subTitleColor})
    G_addLb(self.tab3Banner, ccp(self.rewardX, -5), getlocal("award"), G_getLS(25,16), {anchorCcp=ccp(0.5,1),fColor=G_subTitleColor})

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,G_getH(self.tab3Banner)+180))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)
    self.bgLayer:addChild(topForbidBg2)



    --存储榜单所用的数组 内容为玩家id，爱意值 由第一名到最后依次排列 **tv的idx索引从0开始
    self.nsxMyRank = getlocal("backstage30816")
    self.playerList={}--玩家ID、玩家爱意值、榜单对应奖励
    for k, v in pairs(vo.acCfg.rankList) do
        for i = 1, vo.acCfg.rankList[#vo.acCfg.rankList].rank[2], 1 do
            if self.playerList[i] == nil then
                self.playerList[i]={}
            end
            if i <= v.rank[2] and i >= v.rank[1] then
                self.playerList[i][3] = FormatItem(v.r,nil,true)
                self.playerList[i][1] = "----"
                self.playerList[i][2] = ""
            end
        end
    end
    
    local uid = playerVoApi:getUid()
    local rankNum=0
    for k, v in pairs(vo.rank) do
        if self.playerList == nil or self.playerList[k] == nil then
            break
        end
        if tonumber(v[2])>tonumber(vo.acCfg.rankLimit) then
            if uid == v[1] then
                self.nsxMyRank = k
            end
            self.playerList[k][1] = v[3]
            self.playerList[k][2] = v[2]
            rankNum=rankNum+1
        end
    end

    --tv容器
    self.tvW=G_SW
    self.cellH=60
    self.tvLen=vo.acCfg.rankList[#vo.acCfg.rankList].rank[2] --rankNum
    self.tvH=80
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,self.tvH+30), self.layerNum, CCSizeMake(self.tvW, G_SH - 150 - G_getH(self.tab3Banner)-35-80-30), callFun, callFun2, self.cellH, self.tvLen,{})

    --个人榜单数据以及领取按钮

    local myRankBkg=G_addSp(self.bgLayer, ccp(0,0), "acNsx_rankList_myrankBkg.png", {anchorCcp=ccp(0,0)})

    myRankBkg:setScaleX(G_SW/myRankBkg:getContentSize().width)

    local str1 = getlocal("ac_nsx_lb17",{self.nsxMyRank})
    local str2 = getlocal("ac_nsx_lb18",{vo.nsx_p2})
    if vo.appear and vo.appear > 1 then
        str1 = getlocal("ac_nsx_c"..vo.appear.."_lb17",{self.nsxMyRank})
        str2 = getlocal("ac_nsx_c"..vo.appear.."_lb18",{vo.nsx_p2})
    end

    G_addLb(self.bgLayer, ccp(30, self.tvH/2+5), str1, G_getLS(25,16), {anchorCcp=ccp(0,0),tag=310})
    G_addLb(self.bgLayer, ccp(30, self.tvH/2-5), str2, G_getLS(25,16), {anchorCcp=ccp(0,1),tag=210})
    
    local topForbidBg3 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg3:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg3:setContentSize(CCSizeMake(G_SW,G_getH(myRankBkg)))
    topForbidBg3:setVisible(false)
    topForbidBg3:setAnchorPoint(ccp(0,0))
    topForbidBg3:setPosition(0,0)
    myRankBkg:addChild(topForbidBg3)

    local btnEnable = true
    local btnLbx = getlocal("daily_scene_get")
    local time=base.serverTime
    if vo.rr and vo.rr > 0 then
        btnEnable=false
        btnLbx = getlocal("activity_hadReward")
    elseif vo.acEt - time < 86400 and self.nsxMyRank == getlocal("backstage30816") then
        btnEnable=false
    end

    local tipStr = getlocal("ac_nsx_lb22")
    if vo.appear and vo.appear > 1 then
        tipStr = getlocal("ac_nsx_c"..vo.appear.."_lb22")
    end
    local function nsxGetReward()
        --&&do sth
        local time=base.serverTime
        if vo.acEt - time < 86400 then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.nsx then
                    acNsxVoApi:updateData(sData.data.nsx) 
                    self:updateUI()
                    FormatItem2(sData.data.nsx.reward, true, true)
                    if vo.rr and vo.rr > 0 then
                        G_addBtn(self.bgLayer, self.layerNum+2, ccp(G_getW(self.bgLayer) - 140, self.tvH/2), getlocal("activity_hadReward"), "newUI_btn2.png", "newUI_btn2.png", callFun, {anchorCcp=ccp(0,0.5), touchNum=5, enabled= false,childNum = 5, scale=0.8, fsize=G_getLS(22,16)/0.8})
                    end
                end
                if sData and sData.data and sData.data.tendertech then
                    require("luascript/script/game/gamemodel/tender/tenderTechVoApi")
                    tenderTechVoApi:formatData(sData.data.tendertech)
                end
            end
            socketHelper:nsx_reward(realSwitchSubTab)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        end
    end
    self.rankRewardBtn = G_addBtn(self.bgLayer, self.layerNum+2, ccp(G_getW(self.bgLayer) - 140, self.tvH/2), btnLbx, "newUI_btn2.png", "newUI_btn2.png", nsxGetReward, {anchorCcp=ccp(0,0.5), touchNum=5, enabled= btnEnable,tag=211,lbTag=704,childNum = 3, scale=0.8, fsize=G_getLS(22,16)/0.8})

end

function acNsxTab3:tvHandler(cell,idx,cellH)

    --排行榜
    local listBgSp
    local listH = self.cellH
    local listX = 0
    if idx == 0 then
        listBgSp="acNsx_rankList_1st.png"
        G_addSp(cell, ccp(self.rankX,listH/2), "top1.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    elseif idx == 1 then
        listBgSp="acNsx_rankList_2nd.png"
        G_addSp(cell, ccp(self.rankX,listH/2), "top2.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    elseif idx == 2 then
        listBgSp="acNsx_rankList_3rd.png"
        G_addSp(cell, ccp(self.rankX,listH/2), "top3.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    else
        listBgSp="acNsx_rankList_other.png"
    end

    local listBkg=G_addSp(cell, ccp(listX,listH), listBgSp, {anchorCcp=ccp(0,1)})
    listBkg:setScaleX(G_SW/listBkg:getContentSize().width)
    --listBkg:setScaleY(listH/listBkg:getContentSize().height)

    if self.playerList ~= nil and self.playerList[idx+1][1] ~= nil then
        G_addLb(cell, ccp(self.userIDX, cellH/2), self.playerList[idx+1][1], G_getLS(25,16), {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell, ccp(self.rankX, cellH/2), idx+1, G_getLS(25,16), {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell, ccp(self.rankPropX, cellH/2), self.playerList[idx+1][2], G_getLS(25,16), {anchorCcp=ccp(0.5,0.5)})
        local nsxCount = 0
        for k, v in pairs(self.playerList[idx+1][3]) do
            local rankItem=G_addItem(cell, self.layerNum, ccp(G_SW-5-nsxCount*(cellH-10+5),cellH/2), (cellH-5)*1, self.playerList[idx+1][3][#self.playerList[idx+1][3]-k+1], {anchorCcp=ccp(1,0.5), touchNum=1, isShowNum=true})
            rankItem:setScale(0.43)
            nsxCount = nsxCount + 1
            if self.playerList[idx+1][3][#self.playerList[idx+1][3]-k+1].type=="p" then
                G_showPropDetail2(self.playerList[idx+1][3][#self.playerList[idx+1][3]-k+1].key,rankItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-2)--宝箱
            end
        end
    end


end

function acNsxTab3:updateUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nsx then
            acNsxVoApi:updateData(sData.data.nsx) 
            local vo = acNsxVoApi:getAcVo()
            if vo ~= nil then
                if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
                    if self ~= nil then
                        self:close()
                    end
                elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
                --在此刷新
                    if acNsxTab3:checkCanRefresh() == true then
                        self.playerList={}--玩家ID、玩家爱意值、榜单对应奖励
                        for k, v in pairs(vo.acCfg.rankList) do
                            for i = 1, vo.acCfg.rankList[#vo.acCfg.rankList].rank[2], 1 do
                                if self.playerList[i] == nil then
                                    self.playerList[i]={}
                                end
                                if i <= v.rank[2] and i >= v.rank[1] then
                                    self.playerList[i][3] = FormatItem(v.r,nil,true)
                                    self.playerList[i][1] = "----"
                                    self.playerList[i][2] = ""
                                end
                            end
                        end

                        local uid = playerVoApi:getUid()
                        local rankNum=0
                        for k, v in pairs(vo.rank) do
                            if tonumber(v[2])>tonumber(vo.acCfg.rankLimit) then
                                if uid == v[1] then
                                self.nsxMyRank = k
                                end
                            self.playerList[k][1] = v[3]
                            self.playerList[k][2] = v[2]
                            rankNum=rankNum+1
                            end
                        end

                        local str1 = getlocal("ac_nsx_lb17",{self.nsxMyRank})
                        local str2 = getlocal("ac_nsx_lb18",{vo.nsx_p2})
                        if vo.appear and vo.appear > 1 then
                            str1 = getlocal("ac_nsx_c"..vo.appear.."_lb17",{self.nsxMyRank})
                            str2 = getlocal("ac_nsx_c"..vo.appear.."_lb18",{vo.nsx_p2})
                        end
                        
                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                        local fixLb=tolua.cast(self.tab3Banner:getChildByTag(209),"CCLabelTTF")
                        if (fixLb) then
                            fixLb:setString(getlocal("alliance_email_content93",{vo.nsx_p2}))
                        end
                        local fixLb1=tolua.cast(self.bgLayer:getChildByTag(210),"CCLabelTTF")
                        if (fixLb1) then
                            fixLb1:setString(str1)
                        end
                        local fixLb2=tolua.cast(self.bgLayer:getChildByTag(310),"CCLabelTTF")
                        if (fixLb2) then
                            fixLb2:setString(str2)
                        end
                        --&&local fixBtn=tolua.cast(self.bgLayer:getChildByTag(211),"CCLabelTTF")
                        if self.rankRewardBtn ~= nil and vo.rr > 0 then
                            self.rankRewardBtn:setEnabled(false)
                        end
                        local rankItem = FormatItem(vo.acCfg.rankProp,nil,true)[1]
                        rankItem.num = vo.nsx_p2
                        if self.rankIcon ~= nil then
                            self.rankIcon:removeFromParentAndCleanup(true)
                            self.rankIcon = nil
                            self.rankIcon = G_addItem(self.tab3Banner, self.layerNum+5, ccp(G_getW(self.tab3Banner)-110, 30), 60, rankItem, {anchorCcp=ccp(1,0.5), touchNum=2, isShowNum=false})
                        end
                    end
                end
            end
        end
    end
    socketHelper:nsx_rank(realSwitchSubTab)
    
end

function acNsxTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    spriteController:removeTexture("public/acNsx/acNsxTiny/acNsx_banner.jpg")
    spriteController:removeTexture("public/acNsx/acNsxC2/acNsx_c2_tab3_banner.jpg")
    --eventDispatcher:removeEventListener("nsx.tab3.refresh",self.refreshListener)
    self = nil
    
end
