--[[
	竞技场挑战界面
]]
require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjJjcChallDetailPanel"

acLldjJjcChallengeDialog = commonDialog:new()

function acLldjJjcChallengeDialog:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjJjcChallengeDialog:initTableView()
    self.exChangeBtnTime=6
    --刷新页面
    self.refreshPageLis = handler(self, self.initMain)
    eventDispatcher:addEventListener("lldj.JjcChallenge.refresh", self.refreshPageLis) 

    self.closeLis = handler(self, self.close)
    eventDispatcher:addEventListener("lldj.page.close", self.closeLis) 

    self:initMain()      
end

function acLldjJjcChallengeDialog:dispose()
    eventDispatcher:removeEventListener("lldj.JjcChallenge.refresh", self.refreshPageLis)
    eventDispatcher:removeEventListener("lldj.page.close", self.closeLis)
end

function acLldjJjcChallengeDialog:initMain()

    if self:checkCanRefresh() == false then
        do return end
    end

    self.panelLineBg:setVisible(false)

    self.match, self.limit = acLldjVoApi:getVo():getMatch()

    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)

    local posY = self.bgSize.height - 80
    --加一个底图
    -- G_addSp_noPlist(self.panel, "public/lldj/lldj_jjc_bg.jpg",ccp(0, G_SH-80),{anchorCcp = ccp(0, 1), childNum=0})

	--布阵 挑战次数 换一批
    --布阵
    local function layoutCall()
        if not acLldjVoApi:getVo():isRankOpen() then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_chal_time_limit"), 28)
            return
        end         
        acLldjVoApi:openSetTroopsDialog(self.layerNum + 1)
    end
    G_addBtn(self.panel, self.layerNum, ccp(20, 35), getlocal("lldj_jjc_chall_layout"), "newUI_btn1.png", "newUI_btn1.png", layoutCall, {anchorCcp=ccp(0,0.5)})
 
    --换一批
    local function exchangeCall()
        self.exChangeBtnTime=0
        acLldjVoApi:matching(function()
            --重新匹配下
            eventDispatcher:dispatchEvent("lldj.JjcChallenge.refresh", nil) --刷新页面
        end)
    end

    self.exChangeBtn=G_addBtn(self.panel, self.layerNum, ccp(G_SW-20, 35), getlocal("lldj_jjc_chall_exchange"), "newUI_btn2.png", "newUI_btn2.png", exchangeCall, {anchorCcp=ccp(1,0.5), lbTag=11})
    self:refreshBtn()

    --挑战次数
    self.curChaNum = self.limit.energy --拥有挑战次数
    local maxChaNum = self.limit.tz --初始挑战次数
    local numStr = getlocal("super_weapon_challenge_num") .. self.curChaNum .. "/" .. maxChaNum
    local clb=G_addLb(self.panel, ccp(180, 35 ), numStr, G_getLS(20, 16), {anchorCcp = ccp(0, 0.5)} )

    --加号按钮
    local function addCall()
        self:buyChallengeNum()
    end
    G_addBtn(self.panel, self.layerNum, ccp(G_getPx(clb)+G_getW(clb)+10, 35), "", "newUI_plusBtn.png", "newUI_plusBtn.png", addCall, {anchorCcp=ccp(0,0.5)})

    local myBg = G_addSp(self.panel, ccp(G_SW*0.5, G_is5x(120,90)), "acLldj_rank_cellBkg.png", {anchorCcp=ccp(0.5, 0)} )
    G_addSp(myBg, ccp(50,G_getH(myBg)*0.5), "acLldj_rank_cell_lbBkg.png", {anchorCcp=ccp(0.5, 0.5)} )

    --排名
    local topStr = nil
    local myRank = acLldjVoApi:getVo():getJjcRank()
    local rankSize=30
    local isBold=true
    if myRank and myRank.rank and myRank.rank<9999999 then  
        topStr = myRank.rank -- getlocal("plat_war_my_rank", {})
    else 
        rankSize=G_getLS(22,16)
        isBold=false
        topStr = getlocal("dimensionalWar_out_of_rank") --getlocal("plat_war_my_rank", {})
    end

    local rankX = 50
    local rankY = G_getH(myBg) * 0.5
    local rankLb = G_addWrapLb(myBg, ccp(rankX, rankY), topStr, rankSize, 110, {anchorCcp = ccp(0.5,0.5), boldFlag=isBold, lbType="center"})

    --自己的头像
    rankX = rankX + G_getW(rankLb) * 0.5 + 90
    local headPos = ccp(rankX, rankY)
    local defaultBgName =  "photo1.png"
    --头像背景
    local defaultHeadBg = G_addSp(myBg, headPos, defaultBgName,  { anchorCcp = ccp(0.5, 0.5), opacity=0 })
    -- local headSp = G_addSp(myBg, headPos, defaultBgName,  { anchorCcp = ccp(0.5, 0.5) })
    local pic = playerVoApi:getPic()
    local picBox = playerVoApi:getPicOther()
    local headSp =  playerVoApi:getPlayerPhotoSpGroup(pic,picBox,nil,nil,nil,"playerPhoto_defaultBox.png")
    myBg:addChild(headSp)
    headSp:setAnchorPoint(ccp(0.5, 0.5))
    headSp:setPosition(headPos)

    --玩家名字
    local nameStr = playerVoApi:getPlayerName()
    local myPosX = G_getPx(defaultHeadBg) + G_getW(defaultHeadBg) * 0.5 + 10
    local myPosY = G_getPy(defaultHeadBg) + G_getH(defaultHeadBg) * 0.5 -20
    local nameLb = G_addLb(myBg, ccp(myPosX, myPosY), nameStr, G_getLS(18, 16),{ anchorCcp = ccp(0, 1)})
   
    myPosY = myPosY - G_getH(nameLb) - 20
    --系统强调
    -- local streLb = G_addLb(myBg, ccp(myPosX, myPosY), getlocal("lldj_sys_strength", {myRank.qiangdu}), G_getLS(18,16), {anchorCcp = ccp(0, 1)})

    -- myPosY = myPosY - G_getH(streLb) - 10

    --积分
    local pointStr = getlocal("serverwar_my_point") .. G_getLS("", " ") ..tostring(myRank.score)
    G_addLb(myBg, ccp(myPosX, myPosY), pointStr, G_getLS(18, 16), {anchorCcp = ccp(0, 1)})

    if self.limit.themeId ~= 3 then 
        --buff图标
        local buffInfo = self.limit.buffInfo
        local scale = 0.6

        local effId = buffKeyMatchCodeCfg[buffInfo.id]
        local buffCfgItem = buffEffectCfg[effId]
        local nameStr = getlocal(buffCfgItem.name)

        local troopInfo = acLldjVoApi:getTinfo()
        local warTechAddValue = 0
        -- local vo = acLldjVoApi:getVo()
        -- if vo and vo.st then
        --     attAddRate = warTechVoApi:getAddNumByDes(18, vo.st)
        -- end
        if troopInfo and troopInfo.wtbuff then -- 天梯科技
            warTechAddValue = troopInfo.wtbuff
        end
        local aumUpAddValue = 0
        if troopInfo and troopInfo.armbuff then -- 军装仿生科技
            aumUpAddValue = troopInfo.armbuff
        end
        local realValue = buffInfo.value*(1+warTechAddValue+aumUpAddValue)
        local valueStr = "+" .. G_getPropertyValueStr(buffInfo.id, realValue) 
        local buffDesc = ""
        -- if buffInfo.lv ~= 0 then 
        --     buffDesc = nameStr .. valueStr     
        -- end

        local iconStr="acLldj_buff_icon2.png"
        if buffInfo.id=="dmg" then
            iconStr="acLldj_buff_icon1.png"
        end

        -- local itemTb={lldj={}}
        -- if buffInfo.lv==0 then
        --     if buffInfo.id=="dmg" then
        --         itemTb.lldj.b100=1
        --     else
        --         itemTb.lldj.b200=1
        --     end
        -- else
        --     itemTb.lldj["b"..buffInfo.lv]=1
        -- end

        -- local item=FormatItem(itemTb)[1]

        -- local buffSp = G_addItem(myBg, self.layerNum, ccp(G_getW(myBg) - G_getLS(65,90), G_getH(myBg) * 0.5+20), 100*scale, item, {anchorCcp=ccp(0.5,0.5), touchNum=3, isHideInfoPanelNum=true})
        -- buffSp:setScale(scale)

        -- local buffSp = G_addSp(myBg, ccp( G_getW(myBg) - G_getLS(65,80), G_getH(myBg) * 0.5+20 ), "iconBg_blue.png", {anchorCcp = ccp(0.5,0.5), scale = scale, layerNum = self.layerNum + 1, callFun = function()
           
        local buffSp = G_addSp(myBg, ccp(G_getW(myBg) - G_getLS(65,90), G_getH(myBg) * 0.5+20), "iconBg_blue.png", {anchorCcp = ccp(0.5,0.5),noTouch=true,scale=scale})
        G_addSp(buffSp, getCenterPoint(buffSp), iconStr, {anchorCcp = ccp(0.5,0.5),noTouch=true})
        --等级
        G_addLb(buffSp, ccp(G_getW(buffSp)*0.5-5,  -5 ), G_LV()..buffInfo.lv, G_getLS(18, 16), {anchorCcp = ccp(0.5, 1), fColor = G_ColorGreen, scale = 1/scale}) 
        G_addLb(buffSp, ccp(G_getW(buffSp)*0.5-5,  -40 ), nameStr .. valueStr , G_getLS(18, 16), {anchorCcp = ccp(0.5, 1), fColor = G_ColorGreen, scale = 1/scale}) 
    end

    --挑战列表
    self.smallHeight = 133 --没弹开的
    local btnPosY=130
    local tvWidth = self.bgSize.width
    local tvHeight = posY - btnPosY-G_is5x(30, 0)


    --创建列表

    self.tvHeight = tvHeight
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    self.tv = G_createTableView(tvSize, handler(self, self.getCellNum), handler(self, self.cellSize) , handler(self,self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, btnPosY)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.panel:addChild(self.tv)

    self.numBg = numBg 
    self:refreshTime()  
end

--倒计时
function acLldjJjcChallengeDialog:refreshTime()
    --如果次数小于0 显示倒计时
    local tzNum = acLldjVoApi:getVo():getTzNum()
    if self.curChaNum < tzNum then 
        if self.recoverLb and not tolua.isnull(self.recoverLb) then

        else 
            self.recoverLb = G_addWrapLb(self.panel, ccp( self.bgSize.width * 0.5, G_is5x(80,66)),
                             " ", G_getLS(22, 16), self.bgSize.width, 
                            {lbType = "center", fColor = G_ColorRed, anchorCcp = ccp(0.5, 0)} )
        end
        local status, str = acLldjVoApi:getVo():getRecoverEnergyTime()
        if status == 0 then --不需要显示倒计时
            self.recoverLb:removeFromParentAndCleanup(true)
            self.recoverLb = nil
        elseif status == 1 then --1需要显示倒计时
            self.recoverLb:setString(str)
        elseif status == 2 then --2需要去请求下数据
            self.recoverLb:setString(str)
            eventDispatcher:dispatchEvent("changeThemeDay")
        end   
    else 
        if self.recoverLb and not tolua.isnull(self.recoverLb) then
            self.recoverLb:removeFromParentAndCleanup(true)
            self.recoverLb = nil
        end     
    end
end

function acLldjJjcChallengeDialog:refreshBtn()
    self.exChangeBtnTime=self.exChangeBtnTime+1
    if self.exChangeBtn then
        if self.exChangeBtnTime>5 then
            self.exChangeBtn:setEnabled(true)
            tolua.cast(self.exChangeBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("lldj_jjc_chall_exchange"))
        else
            self.exChangeBtn:setEnabled(false)
            tolua.cast(self.exChangeBtn:getChildByTag(11),"CCLabelTTF"):setString(6-self.exChangeBtnTime)
        end
    end
end

function acLldjJjcChallengeDialog:tick()
    self:refreshBtn() 
    self:refreshTime()
end

function acLldjJjcChallengeDialog:getCellNum()
    return #self.match
end

function acLldjJjcChallengeDialog:cellSize(idx, cellCount)
	return CCSizeMake( self.bgSize.width, self.smallHeight)
end

function acLldjJjcChallengeDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx + 1

--1:uid 
--2:服id
--3:名字
--4: "102",--头像
--5:当前主题强度值
--6:当前主题的积分
--7:部队及其它系统信息
    local info = self.match[index]

    --背景
	local bg = G_addSp(cell, ccp(cSize.width * 0.5, cSize.height) ,"acLldj_rank_cellBkg.png", { childNum = 1, anchorCcp = ccp(0.5, 1)})

	--头像背景
	local defaultHeadBg = G_addSp(bg, ccp(10, G_getH(bg) * 0.5), "photo1.png",  { anchorCcp = ccp(0, 0.5), opacity=0 })

    --头像
    local headId = info[4]
    if headId then  
        local posX = G_getW(defaultHeadBg) * 0.5
        local posY = G_getH(defaultHeadBg) * 0.5
        local headSp =  playerVoApi:getPlayerPhotoSpGroup(headId,nil,nil,nil,nil,"playerPhoto_defaultBox.png")
        defaultHeadBg:addChild(headSp)
        headSp:setAnchorPoint(ccp(0.5, 0.5))
        headSp:setPosition(posX, posY)
        local scale = G_getW(defaultHeadBg) / G_getW(headSp)
        headSp:setScale(scale)
    end


    local lbX = 130
    --buff
    local buffStr = getlocal("moveServer_noHave")
    local buffTb = {}
    local troopsInfo = info[7] or {}
    local buff = troopsInfo.buff 

    if self.limit.themeId ~= 3 then 
        local iconSize = 35
        local buffCfg = acLldjVoApi:getVo():getJdById(buff or 0)
        local effId = buffKeyMatchCodeCfg[buffCfg.id ]
        local buffCfgItem = buffEffectCfg[effId]
        local nameStr = getlocal(buffCfgItem.name)

        local attAddRate = troopsInfo.wtbuff or 0
        local aumUpAddValue = troopsInfo.armbuff or 0
        local realValue = buffCfg.value*(1+attAddRate+aumUpAddValue)
        local valueStr = "+" .. G_getPropertyValueStr(buffCfg.id, realValue) 
        if buff==nil or buff<1 then
            valueStr = "+" .. G_getPropertyValueStr(buffCfg.id, 0) 
        end
        buffStr = nameStr .. valueStr 
        local buffY = 25
        local iconStr="acLldj_buff_icon2.png"
        if buffCfg.id=="dmg" then
            iconStr="acLldj_buff_icon1.png"
        end

        local buffSp = G_addSp(bg, ccp(lbX, buffY), "iconBg_blue.png", {anchorCcp = ccp(0,0.5),noTouch=true})
        local scale = iconSize/G_getW(buffSp)
        buffSp:setScale(scale)  
        
        G_addSp(buffSp, getCenterPoint(buffSp), iconStr, {anchorCcp = ccp(0.5,0.5),noTouch=true})

        local lvStr = G_LV().. "" .. tostring(buffCfg.lv)
        local lvLb=G_addLb(bg, ccp(lbX+35, buffY), lvStr, G_getLS(18,16), {anchorCcp = ccp(0, 0.5)})
        --描述
        G_addLb(bg, ccp(G_getPx(lvLb)+G_getW(lvLb)+5, buffY), buffStr, G_getLS(20,16), {anchorCcp = ccp(0, 0.5)})
    end

    --系统强度
    local lbY = G_getH(bg) -20

    --玩家名字
    G_addLb(bg, ccp(lbX, lbY), acLldjVoApi:getPlayerNameStr(info[3]), 18,{ anchorCcp = ccp(0, 1)})

    -- lbY=lbY-30
    -- G_addLb(bg, ccp( lbX, lbY), getlocal("lldj_sys_strength",{info[5]}), 18 , {anchorCcp = ccp(0, 1)} )
           
    lbY=lbY-30
    G_addLb(bg, ccp( lbX, lbY), getlocal("serverwar_point").." "..info[6], 18 , {anchorCcp = ccp(0, 1)} )

	--挑战按钮
	local function challCall()
        if self.curChaNum > 0 then 
            -- self:showBattle()
            if not acLldjVoApi:getVo():isRankOpen() then 
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    getlocal("lldj_chal_time_limit"), 28)
                return
            end
            --挑战
            acLldjVoApi:battle(index, function(data)
                self:showBattle(data)
            end)
        else --没有挑战次数了
            self:buyChallengeNum()
        end
    end
    G_addBtn(bg, self.layerNum, ccp(G_getW(bg)-10, G_getH(bg)-10), getlocal("lldj_sys_tz"), "newUI_btn2.png", "newUI_btn2.png", challCall, {anchorCcp=ccp(1,1)})
    

    --查看按钮
    local openSeeCall = function ( ... )
        acLldjVoApi:openTroopShow(self.layerNum + 1, info, self)
    end
    G_addBtn(bg, self.layerNum, ccp(G_getW(bg)-10, 5), getlocal("lldj_sys_ck"), "newUI_btn1.png", "newUI_btn1.png", openSeeCall, {anchorCcp=ccp(1,0)})
    

end

--获取作战CellSize大小
function acLldjJjcChallengeDialog:getTotalCellHeight()
    local height = 0
    local num = self:getCellNum()
    for index = 1, num, 1 do
         height = height + self.smallHeight
    end
    return height
end


--report, --播放的战报的动画
--score --本次获得的积分
function acLldjJjcChallengeDialog:showBattle(data)
    -- data = '{"zoneid":1,"data":{"report":{"h":[{},{}],"r":1,"d":{"ad":{},"bd":{},"stats":{"dmg":[0,2025540],"loss":[6000,0]},"sk":[{},{}],"mp":[0,0],"se":[0,0],"d":[["0-1030","0-1030","0-1030"],["112530-556","112530-556","112530-556","112530-556","112530-556","112530-556"],["0-1030","0-1030","0-1030"],["112530-111","0","112530-111","112530-111","112530-111","112530-111"],["0-1030","0-1030","0-1030"],["112530-0","112530-112","0","112530-0","112530-0","112530-0"],["112530-0","112530-0"]],"fd":{},"fa":{}},"t":[[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]],[["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030]]],"p":[["m8",0,1,1000],["eee11",103,0,1000]]},"experi":{"tinfo":{"aitroops":[0,0,0,0,0,0],"equip":"e62","hero":{},"troops":[["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030],["a10033",1030]],"pinfo":[0,0],"ap":0},"info":{"sc":[99,33,0],"te":[2,1],"sts":[1,1,0],"buy":[1,0,0],"win":12,"mc":0,"mt":1637251200,"match":[["m8","-","","",0,0,{"troops":[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]]}],["m10","-","","",0,0,{"troops":[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]]}],["m9","-","","",0,0,{"troops":[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]]}],["m5","-","","",0,0,{"troops":[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]]}],["m6","-","","",0,0,{"troops":[["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000],["a10003",1000]]}]],"r":[0,0,0],"tkp":[0,0],"tk":[{"tz":9},{"tz":3}],"tep":[100,299,399]},"energy":9,"point":0,"st":1636992000,"energycd":1637327253}},"uid":1001563,"ret":0,"ts":1637327254,"cmd":"experi.experi.battle","rnum":22,"msg":"Success"}'
    -- data = G_Json.decode(data).data
    local report = data.report
    -- local isAttacker=true
    -- if report.p[1][3] == 1 then
    --     isAttacker = false
    -- end
    -- --这把有奖励？
    -- local acaward = nil
    -- if data.reward and next(data.reward) then 
    --     acaward = FormatItem(data.reward)
    -- end

    local data={data={report=report}, battleType = G_FIGHT_TYPE_LLDJ, 
                    isAttacker=isAttacker,isReport=false, 
                    tscore = data.tscore,
                    score = data.score,
                    urank = data.urank,
                    uk = data.uk,
                    acaward = acaward,
                    theme = self.limit.themeId, 
                    cfg = acLldjVoApi:getVo().cfg,
                    themePic =  self.limit.themePic }

    battleScene:initData(data,nil, nil, self.layerNum + 1)

    eventDispatcher:dispatchEvent("changeThemeDay", nil) --模拟跨天
end

--买挑战次数
function acLldjJjcChallengeDialog:buyChallengeNum()
    local atz = self.limit.atz --单次购买挑战次数
    local buy = self.limit.buy --购买挑战的次数
    local gm = self.limit.gm --购买挑战次数上限
    local mtz = self.limit.mtz --购买挑战次数价格
    if buy < gm then --可以买
        local cost = mtz[buy + 1] or mtz[#mtz]
        local gems = playerVoApi:getGems()
        if cost > gems then --金币不够
            GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
        else 
            local function buyCall()
                --去买
                acLldjVoApi:buyenergy(cost, function()
                    --自己减下金币
                    playerVoApi:setGems( gems - cost )
                    G_showTipsDialog(getlocal("vip_tequanlibao_goumai_success"))
                    eventDispatcher:dispatchEvent("lldj.JjcChallenge.refresh", nil) --刷新页面
                end)
            end
            local str=getlocal("lldj_chal_change_buy",{cost,atz})
            if gm<99 then
                str=str.."\n"..getlocal("lldj_chal_fight_buy", {self.limit.gm - self.limit.buy})
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1,nil,nil,buyCall,getlocal("cancel"),getlocal("confirm"))
        end
    else 
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_chal_change_tip2"), 28)
    end
end

return acLldjJjcChallengeDialog