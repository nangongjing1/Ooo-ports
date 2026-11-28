// 对 PlayerCheckCollision 跳过画面外的订阅者
SubscribePresistant = function(arg0, arg1, arg2)
{
    if (variable_struct_get(persistantEventStruct, arg1) == undefined)
    {
        variable_struct_set(persistantEventStruct, arg1, []);
    }
    array_push(variable_struct_get(persistantEventStruct, arg1), 
    {
        id: arg0,
        func: arg2
    });
};

SubscribeRoom = function(arg0, arg1, arg2)
{
    if (variable_struct_get(roomEventStruct, arg1) == undefined)
    {
        variable_struct_set(roomEventStruct, arg1, []);
    }
    array_push(variable_struct_get(roomEventStruct, arg1), 
    {
        id: arg0,
        func: arg2
    });
};

Publish = function(arg0, arg1)
{
    var skipInvisible = (arg0 == "PlayerCheckCollision");
    var subscribers = variable_struct_get(persistantEventStruct, arg0);
    if (is_array(subscribers))
    {
        var i = array_length(subscribers) - 1;
        while (i >= 0)
        {
            var subscriber = subscribers[i];
            if (instance_exists(subscriber.id))
            {
                var runIt = true;
                if (skipInvisible)
                {
                    runIt = false;
                    with (subscriber.id)
                    {
                        runIt = visible;
                    }
                }
                if (runIt)
                {
                    subscriber.func(arg1);
                }
            }
            i -= 1;
        }
    }
    subscribers = variable_struct_get(roomEventStruct, arg0);
    if (is_array(subscribers))
    {
        var i = array_length(subscribers) - 1;
        while (i >= 0)
        {
            var subscriber = subscribers[i];
            if (instance_exists(subscriber.id))
            {
                var runIt = true;
                if (skipInvisible)
                {
                    runIt = false;
                    with (subscriber.id)
                    {
                        runIt = visible;
                    }
                }
                if (runIt)
                {
                    subscriber.func(arg1);
                }
            }
            i -= 1;
        }
    }
};

depth = 40;
persistantEventStruct = {};
roomEventStruct = {};
