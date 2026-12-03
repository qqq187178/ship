acQsjcTab3=commonDialog:new()

function acQsjcTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/sjbjc/acSjbjc")
    G_ap("public/kingBattle/kingBattleImage1")
    return nc
end

function acQsjcTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acQsjcTab3:initTableView()
    local bkg1 = G_addSp_noPlist(self.bgLayer, "public/sjbjc/acSjbjc_bg1.jpg", ccp(G_SW/2, G_SH - 120), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.cdLb = G_addLb(bkg1, ccp(G_getW(bkg1)/2,G_getH(bkg1)-15), acQsjcVoApi:getTimeStr2(), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5),fColor=G_ColorYellowPro})

    -- G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 430), {childNum=9,anchorCcp = ccp(0.5,1), opacity = 0, layerNum = self.layerNum,touchNum=9, callFun = function()end})

    -- --玩法提示
    -- local function touchTip()
    --     local tabStr = {}
    --     for i = 1, 5, 1 do
    --         table.insert(tabStr,getlocal("acSjbjc_cgj_info"..i))
    --     end
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum+5,true,true,nil,getlocal("activity_baseLeveling_ruleTitle"),tabStr)
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum+1,ccp(G_SW - 40, G_SH - 80 - 60),"","yellow_info_btn.png","yellow_info_btn.png",touchTip,{anchorCcp=ccp(0.5,0.5)})

    G_addInfoBtn(self.bgLayer,self.layerNum+1,ccp(G_SW-40,G_SH-80-60),G_isZhCNorZhTW() and 6 or 5,"acSjbjc_cgj_info",{anchorCcp=ccp(0.5,0.5),touchNum=7})
    -- G_addMenuInfo(self.bgLayer,self.layerNum,pos,self.tabStr,colorTab,nil,true)
    self:refresh()
end

function acQsjcTab3:updateUI()
    self:refresh()
end


function acQsjcTab3:refresh()
    self:showCgj()
end

function acQsjcTab3:tick()
    local vo = acQsjcVoApi:getAcVo()
    if vo and self.cdLb and tolua.cast(self.cdLb, "CCLabelTTF") then
        self.cdLb:setString(acQsjcVoApi:getTimeStr2())
    end
    if vo and self.bCdLb and tolua.cast(self.bCdLb, "CCLabelTTF") then
        self.bCdLb:setString(acQsjcVoApi:getBetTimeStr(self.type,self.tabIdx))
    end
end

function acQsjcTab3:dispose()
    G_rp("public/sjbjc/acSjbjc")
    G_rp("public/kingBattle/kingBattleImage1")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acQsjcTab3:showCgj()--猜冠军
    if self ~= nil and self.reNode ~= nil then
        self.reNode:removeFromParentAndCleanup(true)
        self.reNode = nil
    end

    self.reNode = CCNode:create()
    self.reNode:setPosition(0,0+G_is5x(0,100))
    self.bgLayer:addChild(self.reNode,3)

    local state,startTime,endTime = acQsjcVoApi:getCgjState()
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()


    local rewardItem,hasNum = FormatItem(cfg.acProp2)[1],acQsjcVoApi:getDb()[2]
    G_addItem(self.reNode, self.layerNum, ccp(G_SW/2-10,G_SH-430), 45, rewardItem, {anchorCcp=ccp(1,0.5),touchNum=7,childNum=3, isNoBg=true})
    G_addLb(self.reNode, ccp(G_SW/2,G_SH-430), hasNum, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})

    local nPosTb = {ccp(95,G_SH-600),ccp(245,G_SH-645),ccp(G_SW-245,G_SH-645),ccp(G_SW-95,G_SH-600), ccp(95,G_SH-815),ccp(245,G_SH-860),ccp(G_SW-245,G_SH-860),ccp(G_SW-95,G_SH-815)}
    for k, v in pairs(cfg.nation) do
        local function bet()
            local useNum = 0
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret and sData.data.qsjc then
                    local useItem = acQsjcVoApi:getCfg().acProp2
                    local useItemId = FormatItem(useItem)[1].id
                    bagVoApi:useItemNumId(useItemId, useNum)
                    acQsjcVoApi:updateData(sData.data.qsjc)
                    self:refresh()
                end
            end 
            local function selCallBack(num)
                if num==nil then
                    self:refresh()
                else
                    useNum = num
                    if acQsjcVoApi:getCgjCanBet(v) == 2 then
                        socketHelper:acSjbjc_bet(2,num,nil,nil,cfg.win[state],v,socketCallback)
                    end
                end
            end

            local params = {}
            params.dataTb = {} -- newSmall的特殊处理参数
            params.selectCallBack = selCallBack
            params.selectMax = hasNum
            params.selectMin = 1
            params.rewardPic = rewardItem.pic
            params.coutryId = v

            require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcBetSD"
            local td = acQsjcBetSD:new(v)
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_sjbjc_lb3"), width = 538, height = 530, data=params}
            td:init(params)
        end
        local isgray = false
        -- if acQsjcVoApi:getCgjCanBet(v) == 0 or acQsjcVoApi:getCgjCanBet(v) == 3 then
        --     isgray = true
        -- end
        local nationBg = G_addSp(self.reNode, nPosTb[k], "acSjbjc_cgj_tBg1.png", {anchorCcp=ccp(0.5,0.5),callFun=bet,layerNum=self.layerNum,touchNum=11,isgray=isgray, scale=0.8, childNum=1})
        G_addSp(nationBg, ccp(G_getW(nationBg)/2,G_getH(nationBg)-25), "acSjbjc_flag_"..v..".png", {childNum=4,anchorCcp=ccp(0.5,1),isgray=isgray, scale=0.9})
        G_addLb(nationBg, ccp(G_getW(nationBg)/2,G_getH(nationBg)-95), getlocal("acSjbjc_cgj_nation"..v), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})

        local str1 = ""
        local str2 = ""
        local fSize = G_getLS(18,16)
        local betNum,winNum = acQsjcVoApi:getCgjBetNum(v)
        local fixY = 11
        local bNums = acQsjcVoApi:getCgjCanBet(v)
        if bNums == 2 then--继续下注
            str1 = getlocal("ac_sjbjc_lb8",{FormatNumber(betNum)})
            str2 = getlocal("ac_sjbjc_lb10",{FormatNumber(winNum)})
            fixY = 0
        elseif bNums == 3 then

        elseif bNums == 1 then--竞猜成功
            str1 = getlocal("acSjbjc_cgj_lb4")
            str2 = ""
            fSize = G_getLS(22,18)
        elseif bNums == 0 then--竞猜失败
            str1 = getlocal("acSjbjc_cgj_lb5")
            str2 = ""
            fSize = G_getLS(22,18)
            G_addSp(nationBg, ccp(G_getW(nationBg)/2,G_getH(nationBg)/2), "acSjbjc_cgj_tBg0.png", {anchorCcp=ccp(0.5,0.5),childNum=2, isGray=true})
        end
        G_addLb(nationBg, ccp(G_getW(nationBg)/2,G_getH(nationBg)-112-fixY), str1, fSize, {childNum=4,anchorCcp = ccp(0.5, 1),fColor=ccc3(253,251,129)})
        G_addLb(nationBg, ccp(G_getW(nationBg)/2,G_getH(nationBg)-137), str2, fSize, {childNum=4,anchorCcp = ccp(0.5, 1),fColor=ccc3(253,251,129)})

        if vo and acQsjcVoApi:canRewardAC(v) then
            local redSp = G_addSp(nationBg, ccp(G_getW(nationBg)/2+66,G_getH(nationBg)/2+80), "acSjbjc_numBg.png", {anchorCcp=ccp(0.5,0.5),scale=0.5, childNum=5})
            redSp:setVisible(acQsjcVoApi:canRewardAC())
        end
    end

    -- 进度条
    local temp = state
    local valueX = 11
    local proBarY = 65-G_is5x(0,100)
    local perTb = {
                [1]=valueX,
                [2]=valueX+(100-2*valueX)/3,
                [3]=valueX+(100-2*valueX)*2/3,
                [4]=valueX+(100-2*valueX),
                [0]=100,
            }
    -- local timeTb = {
    --     {G_getDateStr(vo.st,false,true),G_getDateStr(vo.times[2],false,true)},
    --     {G_getDateStr(vo.times[2],false,true),G_getDateStr(vo.times[3],false,true)},
    --     {G_getDateStr(vo.times[3],false,true),G_getDateStr(vo.times[4],false,true)},
    --     {G_getDateStr(vo.times[4],false,true),G_getDateStr(vo.times[5],false,true)},
    -- }
    AddProgramTimer(self.reNode,ccp(G_SW/2,proBarY),33,44,"","acSjbjc_cgj_pro0.png","acSjbjc_cgj_pro1.png",33,G_SW/640)
    self.progressCheerToSelf = tolua.cast(self.reNode:getChildByTag(33),"CCProgressTimer")
    self.progressCheerToSelf:setPercentage(perTb[temp])
    for i = 1, 4, 1 do
        G_addSp(self.reNode, ccp(G_SW/100*perTb[i],proBarY), "acSjbjc_cgj_node0.png", {anchorCcp=ccp(0.5,0.5),childNum=8})
        if (i <= temp) or (temp == 0) then
            G_addSp(self.reNode, ccp(G_SW/100*perTb[i],proBarY), "acSjbjc_cgj_node.png", {anchorCcp=ccp(0.5,0.5),childNum=9})
        end
        G_addLb(self.reNode, ccp(G_SW/100*perTb[i],proBarY+20), "x"..cfg.win[i], 20, {childNum=4,anchorCcp = ccp(0.5, 0)})
        -- G_addLb(self.reNode, ccp(G_SW/100*perTb[i],proBarY-25), getlocal("local_war_time",timeTb[i]), 20, {childNum=4,anchorCcp = ccp(0.5, 1)})
    end
end
