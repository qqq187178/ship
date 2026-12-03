require "luascript/script/game/gamemodel/bag/bagVo"

bagVoApi={
allBagsVo={},

}
function bagVoApi:clear()
    for k,v in pairs(self.allBagsVo) do
         v=nil
    end
    self.allBagsVo=nil
    self.allBagsVo={}

    -- self:createLocalPropNum()
end

------------------------------------------
function bagVoApi:clearNewItem()
    self.newItemTb = nil
end

function bagVoApi:setNewItem()
    if bagVoApi:getallBagsVo() then
        self.newItemTb = G_clone(bagVoApi:getallBagsVo())
    end
end

function bagVoApi:getNewItem()
    return self.newItemTb
end

--需要显示标记则set为nil或0，不显示设置为1
function bagVoApi:setItemNewMark()
    if bagVoApi:getallBagsVo() and self.newItemTb then
        for k, v in pairs(bagVoApi:getallBagsVo()) do
            if self.newItemTb[k] and self.newItemTb[k].num and v.num then
                if v.num > self.newItemTb[k].num then
                    G_setCache("item_p"..k.."_Viewed",0)
                end
            elseif self.newItemTb[k] == nil then
                G_setCache("item_p"..k.."_Viewed",0)
            end
        end
    end
    bagVoApi:setNewItem()
end

--在关闭背包页面时清空所有标记
function bagVoApi:clearAllNewMark()
    for k, v in pairs(bagVoApi:getallBagsVo()) do
        G_setCache("item_p"..v.id.."_Viewed",1)
    end
end

--需传入pxxxx
function bagVoApi:clearItemNewMark(idx)
    G_setCache("item_"..idx.."_Viewed",1)
end

--返回true则显示标记，返回false不显示
function bagVoApi:getItemNewMark(idx)
    if G_getCache("item_"..idx.."_Viewed") == "1" then
        return false
    end
    return true
end
------------------------------------------

function bagVoApi:getallBagsVo()
    return self.allBagsVo
end

-- 如果本地没有数据，则创建本地存储的物品数量
function bagVoApi:createLocalPropNum()
    for k,v in pairs(G_local_propt_num_tb) do
        local key = v..playerVoApi:getUid()
        local propNum = CCUserDefault:sharedUserDefault():getStringForKey(key)
        if propNum==nil or propNum=="" then
            CCUserDefault:sharedUserDefault():setStringForKey(key,"0")
        end
    end
end

-- 设置本地物品数量 type是类别
function bagVoApi:setLocalPropNum(type,num)
    if type==nil then
        type=-1
    end
    local key = G_local_propt_num_tb[type]
    if key then
        key = key..playerVoApi:getUid()
        CCUserDefault:sharedUserDefault():setStringForKey(key,num)
    end
end

-- 获取本地物品数量 type是类别
function bagVoApi:getLocalPropNum(type)
    if type==nil then
        type=-1
    end
    local num = 0
    local key = G_local_propt_num_tb[type]
    if key then
        key = key..playerVoApi:getUid()
        local str = CCUserDefault:sharedUserDefault():getStringForKey(key)
        if str==nil or str=="" then
            num = 0
        else
            num = tonumber(str)
        end        
    end
    return num
end

-- 获取本地物品数量总和
function bagVoApi:getLocalPropNumAll()
    local num = 0
    for k=1,4 do
        num = num + bagVoApi:getLocalPropNum(k)
    end
    return num
end

-- 获取背包里面所有物品数量
function bagVoApi:getAllItemNum()
    return SizeOfTable(self.allBagsVo)
end

function bagVoApi:addBag(id,num)
    --require "luascript/script/game/gamemodel/bag/bagVo"
    local vo = bagVo:new();
    local ifexist = false;
    for  k,v in pairs(self.allBagsVo) do
        if id==v.id then
            v.num = v.num+num;
            ifexist =true
        end

    end
    
    if ifexist == false then
        local pid="p"..id
        if propCfg[pid]~=nil then
            local isUseable=0
            if propCfg[pid].isUseable=="true" then
                isUseable=1
            end
            vo:initWithData(tonumber(id),num,tonumber(propCfg[pid].sortId),isUseable)
            --table.insert(self.allBagsVo,vo)
            self.allBagsVo[tonumber(vo.id)]=vo
        end
    end

end

-- 背包中所有的物品是否有可以使用的
function bagVoApi:checkIfHadUseableInAll()
    return self:checkIfHadUseable(self.allBagsVo)
end

-- 背包中可以使用的物品的数量
function bagVoApi:getIfHadUseableInAll()
    return self:getIfHadUseableNum(self.allBagsVo)
end

-- 遍历是否有可以使用的物品
function bagVoApi:checkIfHadUseable(items)
    if items == nil then
       return false
    end

    for k,v in pairs(items) do
        if v.isUseable == 1 then
            return true
        end
    end
    return false
end

-- 遍历是否有可以使用的物品,计算数量
function bagVoApi:getIfHadUseableNum(items)
    if items == nil then
       return false
    end
    local itemNum = 0
    for k,v in pairs(items) do
        if v.isUseable == 1 then
            itemNum = itemNum + 1
        end
    end
    return itemNum
end

function bagVoApi:getShopItemByType(type)
    local tab={};
    for  k,v in pairs(self.allBagsVo) do
            local pid="p"..v.id
            if type==-1 or tonumber(propCfg[pid].type)==type then
                table.insert(tab,v)
            end

    end
    table.sort(tab,function(a,b) 
        if a.isUseable and b.isUseable then
            if a.isUseable==b.isUseable then
                return a.sortId<b.sortId 
            else
                return a.isUseable>b.isUseable 
            end
        else
            return a.sortId<b.sortId 
        end
    end)

    return tab;
    
end
function bagVoApi:useItemNumId(id,num)
    if self.allBagsVo[id]~=nil then
        self.allBagsVo[id].num=self.allBagsVo[id].num-num
        if self.allBagsVo[id].num==0 then
            self.allBagsVo[id]=nil
        
        end
    end
    --[[for k,v in pairs(self.allBagsVo) do
        if v.id==id then
            v.num=v.num-num
        end
    end
    ]]
end

function bagVoApi:getItemNumId(id)

     if self.allBagsVo[id]~=nil then

         return self.allBagsVo[id].num
     else
         return 0
     end
   --[[  local num=0
    for k,v in pairs(self.allBagsVo) do
        if tonumber(v.id)==tonumber(id) then
            num=v.num
        end
    
    end
    return num
    ]]
end

function bagVoApi:getItemIcon(pid,bgSize)
    local bgW = 100
    if bgSize then
        bgW = bgSize
    end
    -- print("bagVoApi:getItemIcon: ",pid)
    local id = tonumber(RemoveFirstChar(pid))
    local function touch()
    end
    local sprite
    if (G_curPlatName()=="11" or G_curPlatName()=="androidsevenga") and pid=="p87" then
    -- if pid=="p87" then
        sprite = LuaCCSprite:createWithFileName("public/caidan.png",touch)
    -- elseif propCfg[pid].useGetArmor and pid~="p5250" and pid~="p5251" and pid~="p5252" then
    -- elseif propCfg[pid].useGetArmor and propCfg[pid].useGetArmor.exp == nil then
    --     local reward=G_rewardFromPropCfg(pid)
    --     sprite=armorMatrixVoApi:getArmorMatrixIcon(reward[1].key,bgW,bgW)
    elseif propCfg[pid].Aid then
        local equipId=propCfg[pid].Aid
        local eType=string.sub(equipId,1,1)
        if eType=="a" then
            sprite=accessoryVoApi:getAccessoryIcon(equipId,80,bgW,touch)
        elseif eType=="f" then
            sprite=accessoryVoApi:getFragmentIcon(equipId,80,bgW,touch)
        elseif eType=="p" then
            local pic=accessoryCfg.propCfg[equipId].icon
            sprite=LuaCCSprite:createWithSpriteFrameName(pic,touch)
        end
    -- elseif pid=="p56" or pid == "p4003" or pid == "p4004"  or pid == "p4005" or pid == "p4006" then
    --     sprite = GetBgIcon(propCfg[pid].icon,nil,nil,70,bgW)
    -- elseif pid=="p57" then
    --     sprite = GetBgIcon(propCfg[pid].icon,nil,nil,80,bgW)
    -- elseif pid=="p677" then
    --     sprite = GetBgIcon(propCfg[pid].icon,nil,nil,80,bgW)
    -- elseif pid=="p894" then
    --     sprite = GetBgIcon(propCfg[pid].icon,nil,nil,80,bgW)
    -- elseif pid=="p866" then
    --     sprite = CCSprite:createWithSpriteFrameName("item_prop_866.png") 
    -- elseif pid =="p893" or pid == "p894" or pid=="p4744" or pid=="p4745" then
    --     sprite = GetBgIcon(propCfg[pid].icon,nil,nil,65,bgW)
    -- else
    --     local id = tonumber(RemoveFirstChar(pid))
    --     if id > 2129 and id < 2165 then
    --         sprite = GetBgIcon(propCfg[pid].icon,nil,nil,60,100)
    --     else
    --         sprite = CCSprite:createWithSpriteFrameName(propCfg[pid].icon)
    --     end
    elseif id>=2001 and id<=2128 then
        sprite = GetBgIcon(propCfg[pid].icon,nil,nil,70,bgW)
    elseif id > 2129 and id < 2165 then
        sprite = GetBgIcon(propCfg[pid].icon,nil,nil,60,bgW)
    elseif id>=1288 and id<=1291 then
        sprite = GetBgIcon(propCfg[pid].icon,nil,propCfg[pid].iconbg,80,bgW)
    elseif propCfg[pid].useGetUnlockTender then
        sprite = GetBgIcon(propCfg[pid].icon,nil,propCfg[pid].iconbg,80,bgW)
    elseif propCfg[pid].picNums and propCfg[pid].useGetResource  then
        local item = {p={}}
        item["p"][pid] = 0
        local data = FormatItem(item)[1]
        if data then
            sprite = G_getItemIcon(data,bgW,false)
        end
    elseif propCfg[pid].isNewPic and propCfg[pid].isNewPic == 1 then
        local propData={p={}}
        propData.p[pid]=0
        local itemTb = FormatItem(propData)
        local item = itemTb[1]
        if item then
            sprite = G_getItemIcon(item,90,nil,nil,nil,nil,nil,nil,nil,nil,90)
        end
    else
        local propData={p={}}
        propData.p[pid]=0
        local itemTb = FormatItem(propData)
        local item = itemTb[1]
        if item then
            sprite = G_getItemIcon(item,80,nil,nil,nil,nil,nil,nil,nil,nil,bgW)
        end
    end

    -- if sprite and sprite:getContentSize().width>100 then
    --     sprite:setScale(100/sprite:getContentSize().width)
    -- end
    return sprite
end

function bagVoApi:showUsePropSmallDialog(layerNum,reward,pid,useNum)
    require "luascript/script/game/scene/gamedialog/usePropSmallDialog"
    local sDialog=usePropSmallDialog:new()
    sDialog:init(layerNum,reward,pid,useNum)
    return sDialog
end

function bagVoApi:showSearchSmallDialog(layerNum,pid,callback,targetStr)
    require "luascript/script/game/scene/gamedialog/searchSmallDialog"
    local sDialog=searchSmallDialog:new()
    sDialog:init(layerNum,pid,callback,targetStr)
    return sDialog
end
function bagVoApi:showPropDisplaySmallDialog(layerNum,reward,title,desStr,btnTb,closeCallBack)
    require "luascript/script/game/scene/gamedialog/propDisplaySmallDialog"
    local td=propDisplaySmallDialog:new()
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,560),nil,false,false,layerNum,reward,title,desStr,btnTb,closeCallBack)
    sceneGame:addChild(dialog,layerNum)
end

function bagVoApi:showSearchResultSmallDialog(layerNum,eid)
    require "luascript/script/game/scene/gamedialog/searchResultSmallDialog"
    local sDialog=searchResultSmallDialog:new()
    sDialog:init(layerNum,eid)
    return sDialog
end

function bagVoApi:showSelectSearchSmallDialog(targetName,layerNum)
    require "luascript/script/game/scene/gamedialog/selectSearchSmallDialog"
    local sDialog=selectSearchSmallDialog:new()
    sDialog:init(targetName,layerNum)
    return sDialog
end

--是否显示侦查按钮
function bagVoApi:isShowSearchBtn()
    if propCfg and propCfg["p3304"] and propCfg["p3305"] then
        local num1=self:getItemNumId(3304) or 0
        local num2=self:getItemNumId(3305) or 0
        if (num1 and num1>0) or (num2 and num2>0) then
            return true
        end
    end
    return false
end

--雷达扫描
--pid 道具id(3304，3305)
--targetName 目标名字
function bagVoApi:mapRadarscan(pid,targetName,layerNum,callback,errorCallback,posCallback)
    local function mapRadarscanCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            eventDispatcher:dispatchEvent("prop.dialog.useProp",{})
            if sData and sData.data and sData.data.mail and sData.data.mail.report then
                local reportTb=sData.data.mail.report
                emailVoApi:addEmail(2,reportTb)
                local eid
                for k,v in pairs(reportTb) do
                    eid=v.eid
                end
                if pid=="p3304" then
                    if eid then
                        require "luascript/script/game/scene/gamedialog/emailDetailDialog"
                        local td=emailDetailDialog:new(layerNum+1,2,eid)
                        local ppid=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("search_report_title_"..ppid),false,layerNum+1)
                        sceneGame:addChild(dialog,layerNum+1)
                    end
                elseif pid=="p3305" then
                    if sData.data.radarscan and sData.data.radarscan.lastTs then
                        local lastTs=tonumber(sData.data.radarscan.lastTs) or 0
                        local dataKey="last_use_p3305_time@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                        CCUserDefault:sharedUserDefault():setStringForKey(dataKey,lastTs)
                        CCUserDefault:sharedUserDefault():flush()
                    end
                    if eid then
                        self:showSearchResultSmallDialog(layerNum+1,eid)
                    end
                end
                if posCallback and reportTb[1] and reportTb[1].content and reportTb[1].content.info and reportTb[1].content.info.place then
                    posCallback(reportTb[1].content.info.place)
                elseif posCallback then
                    posCallback()
                end
            end
            if callback then
                callback()
            end
        else
            if errorCallback then
                errorCallback()
            end
        end
    end
    if targetName and targetName~="" then
        if string.lower(targetName)==string.lower(playerVoApi:getPlayerName()) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("can_not_use_for_self"),30)
            do return end
        end
        if pid=="p3304" then
            socketHelper:mapRadarscan(1,targetName,nil,mapRadarscanCallback)
        elseif pid=="p3305" then
            local lastTs=0
            local dataKey="last_use_p3305_time@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local lastTime=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
            if lastTime then
                lastTs=tonumber(lastTime) or 0
            end
            socketHelper:mapRadarscan(2,targetName,lastTs,mapRadarscanCallback)
        end
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("please_input_target_name"),30)
    end
end


--tag 用来发红包的道具id
function bagVoApi:showSelectRedBagDialog(layerNum,tag,sendSuccessFun)
    local pid = "p"..tag
    local function selectChannelFun(useChannel)
        local channelType=useChannel or 1
        if channelType == 3 then
            require "luascript/script/game/gamemodel/friends/friendMailVoApi"
            friendMailVoApi:showSendRedBagSelectFriendDialog(layerNum,tag)
        else
            if playerVoApi:getPlayerLevel() <= 3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("redBag_sendNeedLv"),30)
                do return end
            end
            local pcfg = propCfg[pid]
            if pcfg == nil then
                do return end
            end
            local useSendItem = propCfg[pid].useSendItem
            if useSendItem == nil then
               do return end
            end

            local oneNum = tonumber(useSendItem.num)--每个红包将被分成n份
            local function selectNumCallBack(num)
                if num and num > 0 then
                    local function sendRedPacketsHander()
                        local function useCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                -- eventDispatcher:dispatchEvent("prop.dialog.useProp",{})
                                local redid = sData.data.rbid
                                local redTs = sData.data.redet
                                base.lastSendTime=base.serverTime
                                local sender=playerVoApi:getUid()
                                local senderName=playerVoApi:getPlayerName()
                                local selfAid
                                local selfAlliance=allianceVoApi:getSelfAlliance()
                                if(selfAlliance~=nil)then
                                    selfAid=selfAlliance.aid
                                end
                                
                                local message=getlocal("redBag_name")
                                local subType = 1
                                if channelType == 2 then
                                    subType = 3
                                end
                                
                                local params=playerVoApi:getPlayerDataForChatMsg(subType,1,message)
                                params["redBag"]=redid
                                params["redBagTs"]=redTs
                                -- {subType=subType,contentType=1,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),redBag=redid,redBagTs=redTs}--redBag红包id，redBagTs红包过期时间
                                local aid=playerVoApi:getPlayerAid()
                                if channelType==1 then
                                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                                elseif aid then
                                    if selfAid then
                                        params["redBagAid"] = selfAid
                                    end
                                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("redBag_shareSuccess"..channelType),30) 
                                if sendSuccessFun then
                                    sendSuccessFun()
                                end
                            end
                        end
                        socketHelper:useRedGiftProp(pid,num,channelType,useCallback)
                    end
                    local textStr=getlocal("redBag_sureSend",{num,getlocal(propCfg[pid].name),num * oneNum,getlocal("redBag_useChannel"..channelType),GetTimeStrWithMinUnit(playerCfg.redPacket.existTime,true)})
                    allianceSmallDialog:showOKDialog(sendRedPacketsHander,textStr,layerNum+1,getlocal("dialog_title_prompt")) 
                end
            end
            -- 剩余的红包数量
            local leftRedBagNum = self:getItemNumId(tag) or 0

            -- 可以选择的最大数量
            local selectNumMax = playerCfg.redPacket.useLimit
            if leftRedBagNum < selectNumMax then
                selectNumMax = leftRedBagNum
            end

            local tipStr = getlocal("redBag_selectCostNum",{oneNum})

            smallDialog:showSelectNumDialog("newUI_bkg2.png",CCSizeMake(550,400),CCRect(268, 50, 1, 1),nil,layerNum+1,getlocal("redBag_useChannel"..channelType),selectNumMax,selectNumMax,tipStr,selectNumCallBack)
        end
    end
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
    allianceSmallDialog:selectRedBagTypeDialog("newUI_bkg2.png",CCRect(0, 0, 400, 350),CCRect(268, 50, 1, 1),true,layerNum,selectChannelFun)
end

-- 获取道具的价格
function bagVoApi:getPropGemCost(pid)
    local gemCost = 0
    if propCfg[pid] and propCfg[pid].gemCost then
        gemCost = propCfg[pid].gemCost
    end
    return gemCost
end

function bagVoApi:getPropIsShow(pid)
    local bRet = 0
    if propCfg[pid] and propCfg[pid].isShow then
        bRet = propCfg[pid].isShow
    end
    return bRet
end

--根据字符串匹配内容
function bagVoApi:matchingSearch(searchStr)
    --顺序 按照资源-战斗-宝箱-其它
    local list1 = self:getShopItemByType(2) --资源
    local list2 = self:getShopItemByType(1) --战斗
    local list3 = self:getShopItemByType(3) --宝箱
    local list4 = self:getShopItemByType(4) --其他

    local allSearchList = {}
    for _, item in ipairs(list1) do
        table.insert(allSearchList, item)
    end
    for _, item in ipairs(list2) do
        table.insert(allSearchList, item)
    end
    for _, item in ipairs(list3) do
        table.insert(allSearchList, item)
    end
    for _, item in ipairs(list4) do
        table.insert(allSearchList, item)
    end        
print("jfdslfjdsl....", searchStr)
    local matchStr = string.lower(searchStr) --统一大小写
    --对整个背包道具的名称进行检索，匹配的道具，需要名称中包含玩家输入的全部文字，可以不连续
    local r_list = {} --搜索的结果
    for _, item in ipairs(allSearchList) do
        local pid = "p".. item.id
        local nameStr = getlocal(propCfg[pid].name) -- 名字
        local matchName = string.lower(nameStr)
        local ret = string.match( matchName, matchStr) --先用个最简单的吧
        print("cc...", matchName, matchStr, ret)
        if ret then 
            table.insert(r_list, item)
        end
    end
    -- dump(r_list, "r_list ==>")
    return r_list
end