-- 狭路相逢 退回设置部队的详情小界面
narrowBattleTakeBackFleetSD=newSmallDialog:new()

function narrowBattleTakeBackFleetSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function narrowBattleTakeBackFleetSD:initOtherParams(params)
end

function narrowBattleTakeBackFleetSD:initContent()

    local fleetTb = narrowBattleVoApi:getTakeBackFleetData() or {}
    local fleetNum = SizeOfTable(fleetTb)
    local rowNum = 3
    local lineNum = math.ceil(fleetNum / rowNum)
    local posXTb = G_getIconSequencePosx(2,165,self.conW/2,rowNum)

    self.skinPlistTb = {}
    self.effectPlistTb = {}

    local idx = 1
    for k, v in pairs(fleetTb) do
        
        local fleetSp, skinPlist, effectPlist = tankVoApi:getFleetPicSp(k,function()end,4,true,nil,nil,nil,{})
        fleetSp:setPosition(posXTb[(idx-1)%3+1], self.conH-30-75-math.floor((idx-1)/rowNum)*200)
        self.contentBg:addChild(fleetSp)

        G_addWrapLb(self.contentBg, ccp(G_getPx(fleetSp),G_getPy(fleetSp)-80), v[1]-v[2], 22, 150, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top"})

        idx = idx + 1
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if SizeOfTable(fleetTb) <= 0 then
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                G_showTipsDialog(getlocal("receivereward_received_success"))
                if sData.data and sData.data.reward then
                    FormatItem2(sData.data.reward,false,true)
                end
                self:close()
            end
        end
        socketHelper:narrowBattleAddTank(requestCallBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.conW/2, 60), getlocal("daily_scene_get"), "newUI_btn5.png", "newUI_btn5.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8})
end



